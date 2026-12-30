#!/usr/bin/env python3
"""Check a sealed Linux bundle on a private desktop with real GTK menus."""

import argparse
import json
import os
from pathlib import Path

from PIL import Image, ImageChops

from sidebar_native_acceptance import DesktopRun, fixture, observe


def run(binary, case, theme, locale, scale, narrow):
    case.mkdir(parents=True)
    root = fixture(case)
    output = case / 'ui'
    profile = output / 'xdg_data_home/io.busystack.busymark'
    profile.mkdir(parents=True)
    settings = dict(themeModePreference=theme, localeTag=locale, autoSave=False,
                    trustedGitWorkspacePaths=[str(root)], documentViewMode='source',
                    sidebarVisible=True)
    (profile / 'settings.json').write_text(json.dumps(settings))
    catalog = profile / 'bookmarks.json'
    os.environ['BUSYSTACK_NATIVE_THEME'] = theme
    d = DesktopRun(binary, output, root, scale, locale=locale)

    def click(x, y, button=1):
        d.send('click', x=d.width-x if d.rtl else x, y=y, button=button)

    def snapshot(name):
        d.send('move', x=d.width//2, y=d.height-50)
        d.capture(name)
        rows = observe(d, name)
        general = d.catalog['bookmarkGeneral']
        if name.startswith('add-') or name in ('new-list', 'edit'):
            fields = [r for r in rows if r['role'] == 'text']
            assert [r['name'] for r in fields if r['focused']] == [d.catalog['resourceName']]
            assert len(fields) == (1 if name == 'new-list' else 2)
            assert any(r['name'] == d.catalog['bookmarkList'] for r in rows) == (name != 'new-list')
        if name == 'bookmarks':
            label = general + '\n' + d.catalog['bookmarkDefault']
            assert any(r['name'] == label for r in rows)
        if name == 'details':
            labels = {line for row in rows for line in row['name'].splitlines()}
            for key in ('bookmarkDetails', 'editAction', 'delete', 'bookmarkCreated',
                        'bookmarkUpdated', 'bookmarkList'):
                assert d.catalog[key] in labels, key
            assert not any(r['role'] in ('menu item', 'text') for r in rows)
            assert d.catalog['bookmarkDateUnknown'] not in labels
        if name == 'change-target':
            assert any(r['name'] == d.catalog['bookmarkTarget'] for r in rows)
            assert not any(r['role'] == 'text' for r in rows)
        # Count the accessible controls per destination across the visible
        # panes, including the tab, tree rows, gutter and editor margin.
        def count(title):
            label = d.catalog['bookmarks'] + '\n' + general + ' · ' + title
            return sum(r['role'] == 'button' and r['name'] == label for r in rows)

        if name in ('files-marked', 'toc-marked'):
            assert count('Introduction') == 2
        if name in ('outline-marked', 'source', 'editor', 'dual'):
            assert count('Getting started') == 2
        if name in ('source', 'editor', 'dual'):
            assert count(marks()[-1]['name']) == 1

    def marks():
        if not catalog.exists():
            return []
        return [entry for group in json.loads(catalog.read_text())['lists']
                for entry in group['entries']]

    def accept(name):
        count = len(marks())
        snapshot(name)
        if name == 'add-heading':
            # Physical Return inserts a line break in Description. Return
            # in Name still confirms the dialog.
            d.key('Tab')
            d.send('text', value='review')
            d.key('Return')
            d.send('text', value='links')
            d.key('Shift_L', 'Tab')
        d.key('Return')
        for _ in range(40):
            if len(marks()) == count+1:
                break
            d.send('wait', seconds=.25)
        else:
            raise AssertionError('Return failed to add '+name)
        data = json.loads(catalog.read_text())
        assert data['defaultId'] == data['lastUsedId'] == 'default'
        assert data['lists'][0]['systemNamed']
        added = marks()[-1]
        assert added['createdAt'].endswith('Z') and added['createdAt'] == added['updatedAt']
        d.send('wait', seconds=.5)

    def view(letter):
        d.key('Control_L', 'Shift_L', 'F10')
        d.wait_accessible(lambda rows: any(row['role'] == 'check menu item'
                          and row['showing'] for row in rows), '_view-open')
        d.key(letter)
        d.send('wait', seconds=.8)

    try:
        d.key('Control_L', 'p')
        d.send('text', value='home.md')
        d.key('Return')
        d.send('wait', seconds=2)
        if narrow:
            d.send('resize', width=920, height=850)
            d.width, d.height = 920, 850
        d.sidebar_view('o')
        snapshot('outline')
        click(110, 228 if scale == 1 else 240, 3)
        d.activate_message('addBookmark')
        d.send('wait', seconds=.6)
        snapshot('cancel-add')
        d.key('Escape')
        d.send('wait', seconds=.5)
        assert not catalog.exists()
        click(110, 228 if scale == 1 else 240, 3)
        d.activate_message('addBookmark')
        d.send('wait', seconds=.6)
        accept('add-heading')
        assert marks()[0]['target']['anchor']['headingText'] == 'Getting started'
        assert marks()[0]['description'] == 'review\nlinks'
        snapshot('outline-marked')
        if narrow:
            click(284, 236)
            snapshot('details')
            d.activate_message('editAction')
            d.send('wait', seconds=.5)
            snapshot('edit')
            d.key('Escape')
            d.send('wait', seconds=.5)
        if scale == 1 and not d.rtl:
            # A line below the edited area includes the number, gutter
            # divider and text, clear of the caret and active line highlight.
            def geometry(name):
                with Image.open(output / (name + '.png')) as image:
                    return image.convert('RGB').crop((324, 348, 606, 381))

            before = geometry('outline')
            assert ImageChops.difference(before, geometry('outline-marked')).getbbox() is None
            d.sidebar_view('f')
            click(105, 296, 3)
            d.activate_message('addBookmark')
            d.send('wait', seconds=.6)
            accept('add-topic')
            assert marks()[-1]['name'] == 'Introduction'
            snapshot('files-marked')
            d.sidebar_view('t')
            snapshot('toc-marked')
            d.sidebar_view('o')
            click(446, 226, 3)
            d.activate_message('bookmarkPosition')
            d.send('wait', seconds=.6)
            accept('add-position')
            anchor = marks()[-1]['target']['anchor']
            assert anchor['line'] == 5
            # Inside visible link text, so Editor also has an exact caret.
            text = (root / 'topics/home.md').read_text()
            start = text.index('Review guide')
            assert start < anchor['offset'] < start + len('Review guide')
            snapshot('source')
            assert ImageChops.difference(before, geometry('source')).getbbox() is None
            # Use real pointer input through the transition, including after
            # cancelling and reopening, without invoking accessible actions.
            saved = catalog.read_bytes()
            for _ in range(2):
                click(311, 225)
                snapshot('details')
                click(d.width//2 + 185, d.height//2 + 115)
                snapshot('edit')
                click(d.width//2 - 100, d.height//2 + 25)
                d.wait_accessible(lambda rows: any(
                    r['role'] == 'text' and r['focused'] and
                    r['name'] == d.catalog['bookmarkDescription'] for r in rows
                ), 'edit-description')
                d.key('Escape')
                d.send('wait', seconds=.5)
                assert catalog.read_bytes() == saved
            click(311, 225, 3)
            d.wait_accessible(lambda rows: any(
                r['name'] == d.catalog['bookmarkRemove'] and r['role'] == 'menu item'
                for r in rows), 'indicator-menu')
            d.capture('indicator-menu')
            d.key('Escape')
            d.send('wait', seconds=.5)
            view('e')
            snapshot('editor')
            view('d')
            snapshot('dual')
        d.sidebar_view('m')
        snapshot('bookmarks')
        if scale == 1 and not d.rtl:
            click(200, 129)
            snapshot('new-list')
            d.key('Shift_L', 'r')
            d.send('text', value='eview')
            d.key('Return')
            d.send('wait', seconds=.8)
            assert json.loads(catalog.read_text())['lists'][-1]['name'] == 'Review'
            click(114, 215, 3)
            rows = d.wait_accessible(lambda rows: any(
                r['name'] == d.catalog['bookmarkGoTo'] and r['showing']
                for r in rows), 'bookmark-menu')
            for key in ('openInFiles', 'copyFileName', 'copyPath', 'bookmarkCopy'):
                assert any(r['name'] == d.catalog[key] and r['showing'] for r in rows), key
            d.capture('bookmark-menu')
            d.activate_message('bookmarkChange')
            snapshot('change-target')
            d.key('Escape')
            d.send('wait', seconds=.5)
            click(114, 215, 3)
            d.activate_message('bookmarkEdit')
            snapshot('edit')
            d.key('Escape')
            d.send('wait', seconds=.5)
            click(114, 215)
            d.send('wait', seconds=.8)
            snapshot('selected')
        assert all(b['target']['path'] == str(root/'topics/home.md') for b in marks())
        receipt = d.close()
        assert receipt['outcome'] == 'PASS' and receipt['repositoryUnchanged']
        assert receipt['naturalExit'] and receipt['exitCode'] == 0
        print(case, 'PASS', flush=True)
    finally:
        if d.process.poll() is None:
            d.finish()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('binary', type=Path)
    parser.add_argument('output', type=Path)
    parser.add_argument('--matrix', action='store_true')
    args = parser.parse_args()
    cases = [('light', 'en', 1., False)]
    if args.matrix:
        cases += [('dark', 'en', 1., False), ('dark', 'ar', 1.5, True),
                  ('light', 'de', 1.5, True)]
    for theme, locale, scale, narrow in cases:
        run(args.binary.resolve(), args.output.resolve()/f'{theme}-{locale}',
            theme, locale, scale, narrow)


if __name__ == '__main__':
    main()
