# Mathematical expressions

BusyMark renders supported TeX expressions locally in Reading, Editor and
PDF and HTML exports. Author them within Markdown or Writerside markup.

## Supported source forms

Use single dollar delimiters for inline math in Markdown.

```markdown
Euler's identity is $e^{i\pi}+1=0$.
```

Use the dollar and backtick form for Markdown-sensitive characters.

```markdown
The value is $`\sqrt{x^2+y^2}`$.
```

Use double dollar delimiters or a `math` fence for display math.

````markdown
$$
\int_0^1 x^2\,dx = \frac{1}{3}
$$

```math
\begin{aligned}
a &= b + c \\
d &= e + f
\end{aligned}
```
````

Writerside Markdown additionally treats a `tex` fence and a semantic
`code-block` with `lang="tex"` as display math, and supports inline semantic
markup.

````markdown
```tex
\ce{2H2 + O2 -> 2H2O}
```

<code-block lang="tex">
<![CDATA[\sum_{i=1}^n i < n^2]]>
</code-block>

The domain is <math>\mathbb{R}</math>.
````

The same `<math>` and `<code-block lang="tex">` elements are recognized in
Writerside XML `.topic` files. XML entities and CDATA are supported.
Outside Writerside mode, a `tex` fence remains an ordinary code block.
BusyMark does not add `\(...\)` or `\[...\]` as Markdown delimiters.

## Scientific TeX profile

The included MathJax profile supports base TeX, AMS mathematics,
`newcommand`, `mathtools`, `mhchem`, `boldsymbol`, `braket`, `cancel`, `cases`,
`empheq`, `gensymb`, `units`, and `upgreek`. A command declared with
`newcommand` applies only inside that expression.

BusyMark deliberately does not enable `physics`, because that extension
redefines standard commands. Dynamic package loading and HTML-oriented
extensions—including `autoload`, `require`, `setoptions`, and `texhtml`—are
disabled. A document cannot request another MathJax package or remote font.

## Editing and export

An unfocused Editor-view block shows rendered math. Activating a block that
contains inline math switches that block to its exact Markdown source, including
the delimiters. Leaving the block reparses it and restores rendered math. This
keeps equation source available for selection, copy, undo, and normal text
editing without representing equations as hidden replacement characters.

Inline equations align with surrounding text. Wider display equations can be
scrolled in Reading. Invalid expressions remain visible as source. PDF and
HTML export include supported equations and work offline.

[Writerside math syntax](https://www.jetbrains.com/help/writerside/math-support.html)
