"""Send acceptance input on the caller's isolated X11 display using XTest.

The desktop harness focuses its own test window first. No additional package or
production dependency is required; X11/XTest are supplied by the Linux fixture.
"""
import ctypes
import ctypes.util
import os
import sys

if os.environ.get('BUSYMARK_NATIVE_ACCEPTANCE') != '1':
    raise SystemExit('Only the isolated Notes desktop acceptance harness may invoke this helper.')
bindings = {
    'ctrl+shift+F9': [b'Control_L', b'Shift_L', b'F9'],
    'ctrl+shift+F10': [b'Control_L', b'Shift_L', b'F10'],
    **{letter: [letter.encode()] for letter in 'ftocglbresd'},
    'ctrl+shift+h': [b'Control_L', b'Shift_L', b'h'],
    'ctrl+shift+d': [b'Control_L', b'Shift_L', b'd'],
    'ctrl+shift+r': [b'Control_L', b'Shift_L', b'r'],
    'ctrl+shift+l': [b'Control_L', b'Shift_L', b'l'],
    'ctrl+c': [b'Control_L', b'c'],
    'ctrl+space': [b'Control_L', b'space'],
    'ctrl+o': [b'Control_L', b'o'],
    'F8': [b'F8'],
    'ctrl+a': [b'Control_L', b'a'],
    'alt+enter': [b'Alt_L', b'Return'],
    'ctrl+alt+h': [b'Control_L', b'Alt_L', b'h'],
    'ctrl+alt+s': [b'Control_L', b'Alt_L', b's'],
    'alt+Left': [b'Alt_L', b'Left'],
    'ctrl+b': [b'Control_L', b'b'],
    'altgr+e': [b'ISO_Level3_Shift', b'e'],
    'ctrl+shift+a': [b'Control_L', b'Shift_L', b'a'],
    'ctrl+alt+y': [b'Control_L', b'Alt_L', b'y'],
    'ctrl+alt+b': [b'Control_L', b'Alt_L', b'b'],
    'F12': [b'F12'],
    'ctrl+f': [b'Control_L', b'f'],
    'ctrl+shift+f': [b'Control_L', b'Shift_L', b'f'],
    'ctrl+shift+t': [b'Control_L', b'Shift_L', b't'],
    'ctrl+alt+o': [b'Control_L', b'Alt_L', b'o'],
    'ctrl+alt+k': [b'Control_L', b'Alt_L', b'k'],
    'ctrl+k': [b'Control_L', b'k'],
    'ctrl+p': [b'Control_L', b'p'],
    'ctrl+shift+p': [b'Control_L', b'Shift_L', b'p'],
    'escape': [b'Escape'],
    'home': [b'Home'],
    'end': [b'End'],
    'shift+F10': [b'Shift_L', b'F10'],
    'menu': [b'Menu'],
    'page-down': [b'Next'],
    'page-up': [b'Prior'],
    'down': [b'Down'],
    'up': [b'Up'],
    'left': [b'Left'],
    'right': [b'Right'],
    'tab': [b'Tab'],
    'shift+tab': [b'Shift_L', b'Tab'],
    'ctrl+z': [b'Control_L', b'z'],
    'ctrl+shift+z': [b'Control_L', b'Shift_L', b'z'],
    'enter': [b'Return'],
}
click = len(sys.argv) == 5 and sys.argv[1] == 'click' and sys.argv[4] in ('1', '3')
if not click and (len(sys.argv) != 2 or sys.argv[1] not in bindings):
    raise SystemExit('Expected an acceptance key or click X Y BUTTON.')
x11 = ctypes.CDLL(ctypes.util.find_library('X11'))
xtest = ctypes.CDLL(ctypes.util.find_library('Xtst'))
x11.XOpenDisplay.argtypes = [ctypes.c_char_p]
x11.XOpenDisplay.restype = ctypes.c_void_p
x11.XStringToKeysym.argtypes = [ctypes.c_char_p]
x11.XStringToKeysym.restype = ctypes.c_ulong
x11.XKeysymToKeycode.argtypes = [ctypes.c_void_p, ctypes.c_ulong]
x11.XKeysymToKeycode.restype = ctypes.c_uint
x11.XFlush.argtypes = [ctypes.c_void_p]
x11.XCloseDisplay.argtypes = [ctypes.c_void_p]
xtest.XTestFakeKeyEvent.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_int, ctypes.c_ulong]
display = x11.XOpenDisplay(os.environ['DISPLAY'].encode())
if not display:
    raise SystemExit('Cannot open the isolated test display.')
try:
    if click:
        x, y, button = map(int, sys.argv[2:])
        xtest.XTestFakeMotionEvent.argtypes = [
            ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_int, ctypes.c_ulong,
        ]
        xtest.XTestFakeButtonEvent.argtypes = xtest.XTestFakeKeyEvent.argtypes
        if not xtest.XTestFakeMotionEvent(display, 0, x, y, 0):
            raise RuntimeError('Native pointer motion failed.')
        for pressed in (1, 0):
            if not xtest.XTestFakeButtonEvent(display, button, pressed, 0):
                raise RuntimeError('Native pointer click failed.')
    else:
        codes = [x11.XKeysymToKeycode(display, x11.XStringToKeysym(key))
                 for key in bindings[sys.argv[1]]]
        for code, pressed in ([(code, 1) for code in codes] +
                              [(code, 0) for code in reversed(codes)]):
            if not xtest.XTestFakeKeyEvent(display, code, pressed, 0):
                raise RuntimeError('Native key injection failed.')
    x11.XFlush(display)
finally:
    x11.XCloseDisplay(display)
