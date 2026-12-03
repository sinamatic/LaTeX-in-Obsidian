# Ohm Projektbericht

Projekt-/Praktikumsbericht mit schlichter Titelseite, Kapitel ohne „Kapitel“-Vorsatz.

- Auswahl in `main.md`: `vorlage: Ohm Projektbericht` oder als Link `vorlage: "[[Ohm Projektbericht]]"`
- Checkbox `zweiseitig`: doppelseitig mit 1 cm Bindungsrand innen
- Logo: `_pandoc/assets/ohm-eduArt-logo.png`

> [!info] So funktioniert diese Datei
> `build.sh` verwendet nur den Inhalt des `latex`-Codeblocks unten als Pandoc-Template. Alles außerhalb davon ist Dokumentation.
> `$variable$` sind Werte aus dem YAML-Kopf von `main.md`, `$body$` ist der eigentliche Text.
> Neue Vorlage: diese Notiz kopieren, umbenennen, in `main.md` eintragen.

```latex
$--
$-- Ohm Projektbericht – Projekt-/Praktikumsbericht, schlichte Titelseite
$-- Wird in main.md gewählt mit:  vorlage: Ohm Projektbericht
$-- Checkbox "zweiseitig" in den Metadaten: doppelseitiger Druck mit Bindungsrand.
$-- Nutzt Pandocs Standard-Bausteine ($common.latex()$ usw.), damit alles, was
$-- Pandoc erzeugt (Tabellen, Code, Literatur), sicher kompiliert.
$--
$document-metadata.latex()$
$passoptions.latex()$
\documentclass[
$if(babel-lang)$
  $babel-lang$,
$endif$
  paper=a4,
  fontsize=$if(fontsize)$$fontsize$$else$11pt$endif$,
  twoside=$if(zweiseitig)$true$else$false$endif$,
  open=$if(zweiseitig)$right$else$any$endif$,
  chapterprefix=false,
  headings=normal,
  parskip=half,
  numbers=noenddot,
  listof=totoc,
$for(classoption)$
  $classoption$,
$endfor$
]{scrreprt}
$--
\usepackage{xcolor}
\usepackage{amsmath,amssymb}
% Ränder: zweiseitig 1 cm extra an der Innenkante für die Bindung
\usepackage[a4paper,top=3cm,bottom=3cm,inner=3cm,outer=3cm$if(zweiseitig)$,bindingoffset=1cm$endif$]{geometry}
$if(numbersections)$
\setcounter{secnumdepth}{$if(secnumdepth)$$secnumdepth$$else$3$endif$}
$else$
\setcounter{secnumdepth}{-\maxdimen}
$endif$
$fonts.latex()$
$font-settings.latex()$
$common.latex()$

% ---------------------------------------------------------------- Farben
\definecolor{ohmred}{HTML}{E52329}
\definecolor{ohmblue}{cmyk}{1,0.7,0.1,0.6}
\definecolor{callout-blue}{HTML}{086DDD}
\definecolor{callout-green}{HTML}{08B94E}
\definecolor{callout-orange}{HTML}{EC7500}
\definecolor{callout-red}{HTML}{E93147}
\definecolor{callout-purple}{HTML}{7852EE}
\definecolor{callout-gray}{HTML}{7F7F7F}

% ---------------------------------------------------------------- Schrift & Überschriften
\setkomafont{disposition}{\normalfont\bfseries}
\setkomafont{chapterprefix}{\normalsize\mdseries\color{ohmred}}
\setkomafont{captionlabel}{\bfseries}
\renewcommand*{\chapterformat}{%
  \IfUsePrefixLine{\chapapp~\thechapter\autodot}{\thechapter\autodot\enskip}}
\RedeclareSectionCommand[beforeskip=2em,afterskip=2em]{chapter}
\usepackage{scrlayer-scrpage}
\pagestyle{scrheadings}
\clearpairofpagestyles
\ofoot*{\pagemark}
$if(linestretch)$
\usepackage{setspace}
\setstretch{$linestretch$}
$endif$

% ---------------------------------------------------------------- Abbildungen
\usepackage{float}
\floatplacement{figure}{htbp}

% ---------------------------------------------------------------- Obsidian-Callouts
\usepackage[most]{tcolorbox}
\newtcolorbox{obscallout}[2]{%
  enhanced, breakable, sharp corners,
  colback=callout-#1!6, colframe=callout-#1,
  boxrule=0pt, leftrule=3pt, toprule=0pt, bottomrule=0pt, rightrule=0pt,
  coltitle=callout-#1!75!black, colbacktitle=callout-#1!6,
  fonttitle=\bfseries, title={#2},
  before skip=1em, after skip=1em}

$for(header-includes)$
$header-includes$
$endfor$
$after-header-includes.latex()$
$hypersetup.latex()$

% ---------------------------------------------------------------- Querverweise
\usepackage[noabbrev]{cleveref}
\crefname{equation}{Gleichung}{Gleichungen}
\Crefname{equation}{Gleichung}{Gleichungen}

% ---------------------------------------------------------------- Glossar
$if(glossar-definitionen)$
\usepackage[$if(hat-akronyme)$acronym,$endif$toc,nonumberlist,nopostdot,nogroupskip]{glossaries}
\setacronymstyle{long-short}
\makenoidxglossaries
$glossar-definitionen$
$endif$

$if(title-meta)$
\title{$title$}
$endif$
\author{$for(author)$$author$$sep$ \and $endfor$}
\date{$if(date)$$date$$else$\today$endif$}

\begin{document}

\begin{titlepage}
  \raggedright
  \includegraphics[width=\linewidth,height=2.5cm,keepaspectratio]{$vorlagen-pfad$/assets/ohm-eduArt-logo.png}\par
  \vspace{0.5cm}
  {\large $if(fakultaet)$$fakultaet$$else$Fakultät Informatik$endif$\par}
  \vspace{4cm}
  {\color{ohmred}\large $if(art)$$art$$else$Projektbericht$endif$\par}
  \vspace{0.5cm}
  {\huge\bfseries $title$\par}
$if(subtitle)$
  \vspace{0.5cm}
  {\Large $subtitle$\par}
$endif$
  \vfill
  \begin{tabular}{@{}ll}
    Autor:in: & $for(author)$$author$$sep$, $endfor$ \\
$if(matrikelnummer)$
    Matrikelnummer: & $matrikelnummer$ \\
$endif$
$if(studiengang)$
    Studiengang: & $studiengang$ \\
$endif$
$if(betreuer)$
    Betreuung: & $betreuer$ \\
$endif$
    Datum: & $if(date)$$date$$else$\today$endif$ \\
  \end{tabular}
\end{titlepage}

\pagenumbering{roman}
$if(kurzfassung)$
\addchap*{Kurzfassung}
$kurzfassung$
$endif$
$if(abstract)$
\addchap*{Abstract}
$abstract$
$endif$
$if(toc)$
{\setcounter{tocdepth}{$toc-depth$}
\tableofcontents}
$endif$
$if(lof)$
\listoffigures
$endif$
$if(lot)$
\listoftables
$endif$
$if(hat-akronyme)$
\printnoidxglossary[type=\acronymtype,title={Abkürzungsverzeichnis}]
$endif$
$if(hat-glossar)$
\printnoidxglossary[title={Glossar}]
$endif$

\clearpage
\pagenumbering{arabic}

$body$

$for(include-after)$
$include-after$
$endfor$
\end{document}
```
