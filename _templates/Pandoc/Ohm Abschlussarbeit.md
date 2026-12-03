# Ohm Abschlussarbeit

Bachelor-/Masterarbeit im Stil der TH Nürnberg (Layout nach `typst-ohm`).

- Auswahl in `main.md`: `vorlage: Ohm Abschlussarbeit` oder als Link `vorlage: "[[Ohm Abschlussarbeit]]"`
- Checkbox `zweiseitig`: doppelseitig, Kapitel beginnen rechts, innen 1 cm Bindungsrand (`bindingoffset=1cm`)
- Logo: `_pandoc/assets/ohm-eduArt-logo.png`
- Aufbau: Titelseite → Sperrvermerk, Kurzfassung, Abstract, Danksagung (römische Seitenzahlen) → Verzeichnisse, Abkürzungen, Glossar → Inhalt (arabisch) → optional Eigenständigkeitserklärung

> [!info] So funktioniert diese Datei
> `build.sh` verwendet nur den Inhalt des `latex`-Codeblocks unten als Pandoc-Template. Alles außerhalb davon ist Dokumentation.
> `$variable$` sind Werte aus dem YAML-Kopf von `main.md`, `$body$` ist der eigentliche Text.
> Neue Vorlage: diese Notiz kopieren, umbenennen, in `main.md` eintragen.

```latex
$--
$-- Ohm Abschlussarbeit – Bachelor-/Masterarbeit, Layout nach typst-ohm
$-- Wird in main.md gewählt mit:  vorlage: Ohm Abschlussarbeit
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
  chapterprefix=true,
  appendixprefix=true,
  headings=big,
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

% ================================================================ Titelseite
\begin{titlepage}
  \newgeometry{top=2.5cm,bottom=2.5cm,inner=3cm,outer=3cm}
  \centering
  \includegraphics[width=\linewidth,height=2.5cm,keepaspectratio]{$vorlagen-pfad$/assets/ohm-eduArt-logo.png}\par
  \vspace{1cm}
  {\Large $if(fakultaet)$$fakultaet$$else$Fakultät Informatik$endif$\par}
  \vspace{2cm}
  {\huge\bfseries $title$\par}
$if(subtitle)$
  \vspace{0.5cm}
  {\Large $subtitle$\par}
$endif$
  \vspace{1cm}
  {\large $if(art)$$art$$else$Masterarbeit$endif$$if(studiengang)$ im Studiengang $studiengang$$endif$\par}
  \vspace{1cm}
  vorgelegt von\par
  \vspace{0.25cm}
  {\large $for(author)$$author$$sep$, $endfor$\par}
$if(matrikelnummer)$
  \vspace{0.25cm}
  {\small Matrikelnummer: $matrikelnummer$\par}
$endif$
  \vfill
$if(erstgutachter)$
  \begin{tabular}{rl}
    Erstgutachter: & $erstgutachter$ \\
$if(zweitgutachter)$
    Zweitgutachter: & $zweitgutachter$ \\
$endif$
$if(betreuer)$
    Betreuer: & $betreuer$ \\
$endif$
  \end{tabular}\par
  \vspace{1cm}
$endif$
  $if(date)$$date$$else$\textcopyright{} \the\year$endif$\par
  \vspace{1cm}
  \raggedright\small
  Dieses Werk einschließlich seiner Teile ist urheberrechtlich geschützt.
  Jede Verwertung außerhalb der engen Grenzen des Urheberrechtgesetzes ist ohne
  Zustimmung der verfassenden Person unzulässig und strafbar. Das gilt
  insbesondere für Vervielfältigungen, Übersetzungen, Mikroverfilmungen sowie die
  Einspeicherung und Verarbeitung in elektronischen Systemen.
  \restoregeometry
\end{titlepage}

\pagenumbering{Roman}

% ================================================================ Vorspann
$if(sperrvermerk)$
\addchap*{Sperrvermerk}
$sperrvermerk$
$endif$
$if(kurzfassung)$
\addchap*{Kurzfassung}
$kurzfassung$
$endif$
$if(abstract)$
\addchap*{Abstract}
$abstract$
$endif$
$if(danksagung)$
\addchap*{Danksagung}
$danksagung$
$endif$
$for(include-before)$
$include-before$
$endfor$

$if(toc)$
{\setcounter{tocdepth}{$toc-depth$}
\tableofcontents}
$endif$
$if(verzeichnisse-hinten)$
$else$
$if(lof)$
\listoffigures
$endif$
$if(lot)$
\listoftables
$endif$
$endif$
$if(hat-akronyme)$
\printnoidxglossary[type=\acronymtype,title={Abkürzungsverzeichnis}]
$endif$
$if(hat-glossar)$
\printnoidxglossary[title={Glossar}]
$endif$

\cleardoublepage
\pagenumbering{arabic}

% ================================================================ Inhalt
$body$

$if(verzeichnisse-hinten)$
$if(lof)$
\listoffigures
$endif$
$if(lot)$
\listoftables
$endif$
$endif$

% ================================================================ Erklärung
$if(erklaerung)$
\addchap*{Eigenständigkeitserklärung}
Hiermit versichere ich, dass ich die vorliegende Arbeit selbstständig verfasst und
keine anderen als die angegebenen Quellen und Hilfsmittel benutzt habe. Alle
Stellen, die wörtlich oder sinngemäß aus Quellen übernommen wurden, sind als
solche kenntlich gemacht. Die Arbeit wurde in gleicher oder ähnlicher Form noch
keiner anderen Prüfungsbehörde vorgelegt.

\vspace{2cm}
\noindent\begin{tabular}{@{}p{6cm}p{1cm}p{6cm}@{}}
  \hrule & & \hrule \\
  $if(ort)$$ort$$else$Nürnberg$endif$, Datum & & $for(author)$$author$$sep$, $endfor$
\end{tabular}
$endif$

$for(include-after)$
$include-after$
$endfor$
\end{document}
```
