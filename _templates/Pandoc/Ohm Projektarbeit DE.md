# Ohm Projektarbeit DE

Deutsche Projekt-/Abschlussarbeit an der TH Nürnberg. Aufbau wie [[Ohm EduArt Thesis EN]], aber mit deutschem Deckblatt (nach `cover.tex` der Projektberichte DroneVerse), reinem OHM-Logo, 12 pt und dem Code-Stil der Projektberichte (Rahmen, Zeilennummern, farbige Syntax).

- Auswahl in der Hauptnotiz: `vorlage: "[[Ohm Projektarbeit DE]]"`
- Checkbox `zweiseitig`: doppelseitig mit 0,8 cm Bindungsrand
- Deckblatt-Felder: `title`, `subtitle`, `art` (z. B. Projektbericht), `studiengang`, `author` (Liste, je Zeile eine Person), `matrikelnummer`, `semester`, `abgabedatum`, `fakultaet`, `erstgutachter`, `zweitgutachter`, `betreuer`, `unternehmen`, `logo` (Standard: OHM-Logo)
- Vorspann: `abstract` (+ `keywords` → „Schlagwörter“), `kurzfassung`
- Verzeichnisse am Ende per Kommentar in der Hauptnotiz: `<!-- abbildungsverzeichnis -->`, `<!-- tabellenverzeichnis -->`, `<!-- listingverzeichnis -->`, `<!-- literaturverzeichnis -->`, `<!-- glossar -->`
- `tabellenstil: linien`, `codestil: listings` wie in der englischen Vorlage

> [!info] So funktioniert diese Datei
> `build.sh` verwendet nur den Inhalt des `latex`-Codeblocks unten als Pandoc-Template. Alles außerhalb davon ist Dokumentation.

```latex
$--
$-- Ohm Projektarbeit DE – nach thesis.tex / cover.tex der Projektberichte DroneVerse
$--
$document-metadata.latex()$
$passoptions.latex()$
\documentclass[
$if(babel-lang)$
  $babel-lang$,
$endif$
  fontsize=$if(fontsize)$$fontsize$$else$12pt$endif$,
  a4paper,
  sfdefaults=false,
  toc=chapterentrywithdots,
$if(zweiseitig)$
  twoside,openright,
$else$
  oneside,openany,
$endif$
  titlepage,
  parskip=half,
  headings=normal,
  listof=totoc,
  bibliography=totoc,
  index=totoc,
  captions=tableheading,
  chapterprefix,
  listof=flat,
  final,
$for(classoption)$
  $classoption$,
$endfor$
]{scrbook}
\usepackage[table]{xcolor}
\usepackage{amsmath,amssymb}
\setcounter{secnumdepth}{3}
$fonts.latex()$
$font-settings.latex()$
$common.latex()$

% ---------------------------------------------------------------- Kopf- und Fußzeile
\usepackage[automark]{scrlayer-scrpage}
\pagestyle{scrheadings}
\clearpairofpagestyles
\ihead{\headmark}
\chead{}
\cfoot*{\pagemark}
\renewcommand*\chaptermarkformat{\chapappifchapterprefix{\ }\thechapter.\enskip}

% ---------------------------------------------------------------- Inhaltsverzeichnis
\RedeclareSectionCommand[tocindent=0pt]{section}
\RedeclareSectionCommand[tocindent=10pt]{subsection}
\usepackage{scrhack}

% ---------------------------------------------------------------- Pakete
\usepackage{relsize,textcomp}
\usepackage{siunitx}
\usepackage{float}
\usepackage{tabularx,ragged2e,lscape,xltabular}

% Tabellen im Linien-Stil (tabellenstil: linien) – wie die xltabular-Tabellen der BA
\newcommand{\obstabstart}{\begingroup\small\renewcommand{\arraystretch}{1.22}%
  \setlength{\arrayrulewidth}{0.3pt}\arrayrulecolor{black!28}}
\newcommand{\obstabend}{\endgroup}
\newcommand{\obstabfirst}{\itshape\RaggedRight\hyphenpenalty=10000\exhyphenpenalty=10000\arraybackslash}
\newcommand{\obstabcol}{\RaggedRight\arraybackslash}
\newcommand{\obstabrule}{\color{black!28}\vrule width 0.3pt}
\newcommand{\obstabhead}{\rowcolor{black!12}}
\usepackage{paralist}
\usepackage{caption}
\captionsetup[figure]{
  format=hang,
  justification=raggedright,
  singlelinecheck=false,
  labelfont=it}
\setlength{\skip\footins}{1.5\baselineskip}

% ---------------------------------------------------------------- Seite
\usepackage{setspace}
\usepackage{geometry}
\geometry{paper=a4paper,left=2.5cm,top=3.0cm$if(zweiseitig)$,bindingoffset=.8cm$endif$}
\onehalfspacing
\frenchspacing
\clubpenalty=10000
\widowpenalty=10000
\displaywidowpenalty=10000

% ---------------------------------------------------------------- Code (listings) – wie in den Projektberichten
\usepackage{listings}
\lstset{
  basicstyle=\ttfamily\small,
  tabsize=3,
  extendedchars=true,
  frame=single,
  showstringspaces=false,
  numbers=left,
  numberstyle=\small\color{gray},
  keywordstyle=\color{blue},
  commentstyle=\color{magenta},
  stringstyle=\color{red},
  breaklines=true,
  breakautoindent=true}

% ---------------------------------------------------------------- Obsidian-Callouts
\definecolor{callout-blue}{HTML}{086DDD}
\definecolor{callout-green}{HTML}{08B94E}
\definecolor{callout-orange}{HTML}{EC7500}
\definecolor{callout-red}{HTML}{E93147}
\definecolor{callout-purple}{HTML}{7852EE}
\definecolor{callout-gray}{HTML}{7F7F7F}
\usepackage[most]{tcolorbox}
\newtcolorbox{obscallout}[2]{%
  enhanced, breakable, sharp corners,
  colback=callout-#1!6, colframe=callout-#1,
  boxrule=0pt, leftrule=3pt, toprule=0pt, bottomrule=0pt, rightrule=0pt,
  coltitle=callout-#1!75!black, colbacktitle=callout-#1!6,
  fonttitle=\bfseries, title={#2},
  before skip=1em, after skip=1em}

% ---------------------------------------------------------------- Kürzel
\newcommand{\ua}{\mbox{u.\,a.\ }}
\newcommand{\zB}{\mbox{z.\,B.\ }}
\newcommand{\dahe}{\mbox{d.\,h.,\ }}
\newcommand{\bzw}{\mbox{bzw.\ }}
\newcommand{\bzgl}{\mbox{bzgl.\ }}
\newcommand{\eg}{\mbox{e.\,g.\ }}
\newcommand{\ie}{\mbox{i.\,e.\ }}
\newcommand{\wrt}{\mbox{w.\,r.\,t.\ }}
\newcommand{\etal}{\mbox{\emph{et\,al.\ }}}

$for(header-includes)$
$header-includes$
$endfor$
$after-header-includes.latex()$
$hypersetup.latex()$

% ---------------------------------------------------------------- Links (farbig wie im Original)
\definecolor{citationgreen}{HTML}{168A0A}
\definecolor{referencered}{HTML}{9A2720}
\hypersetup{
  bookmarks=true, bookmarksopen=true, bookmarksnumbered=true, bookmarksopenlevel=1,
  pdfcreator={$for(author)$$author$$sep$, $endfor$},
  pdfpagelabels=true, colorlinks=true,
  linkcolor=referencered, urlcolor=citationgreen, anchorcolor=black,
  citecolor=citationgreen, filecolor=citationgreen, menucolor=referencered,
  plainpages=false, hypertexnames=true, linktocpage=true}

% ---------------------------------------------------------------- Querverweise
\usepackage[noabbrev]{cleveref}

% ---------------------------------------------------------------- Abbildungs-/Tabellenverzeichnis
% linktoc=all nur in Abbildungs-/Tabellenverzeichnis (wie list_of_figures.tex)
\let\origlistoffigures\listoffigures
\renewcommand{\listoffigures}{\begingroup\sloppy\hypersetup{linktoc=all}\origlistoffigures\endgroup}
\let\origlistoftables\listoftables
\renewcommand{\listoftables}{\begingroup\sloppy\hypersetup{linktoc=all}\origlistoftables\endgroup}
\DeclareTOCStyleEntry[indent=0pt,numwidth=3em]{tocline}{figure}
\DeclareTOCStyleEntry[indent=0pt,numwidth=3em]{tocline}{table}
$if(abbildungsverzeichnis-hinweis)$
\AfterTOCHead[lof]{\noindent $abbildungsverzeichnis-hinweis$\par\medskip}
$endif$

% ---------------------------------------------------------------- Glossar
$if(glossar-definitionen)$
\usepackage[$if(hat-akronyme)$acronym,$endif$toc,nonumberlist,nopostdot,nogroupskip]{glossaries}
\setacronymstyle{long-short}
\makenoidxglossaries
\setglossarystyle{list}
$glossar-definitionen$
$endif$

\begin{document}
\raggedbottom
\sloppy
\setcounter{tocdepth}{$if(toc-depth)$$toc-depth$$else$2$endif$}

\frontmatter
% ================================================================ Deckblatt
\thispagestyle{empty}
\pdfbookmark[1]{Cover}{cov}
\begin{titlepage}
\begin{center}
\includegraphics[width=\linewidth]{$if(logo)$$logo$$else$$vorlagen-pfad$/assets/ohm-logo.png$endif$}\\[1cm]
\LARGE{$if(fakultaet)$$fakultaet$$else$Fakultät Elektrotechnik Feinwerktechnik Informationstechnik$endif$}\\[0.5cm]

\huge
\textbf{$title$}\\[0.5cm]
$if(subtitle)$
\Large $subtitle$\\[0.5cm]
$endif$
\Large
$if(art)$$art$$else$Projektbericht$endif$$if(studiengang)$~im Studiengang $studiengang$$endif$\\[0.5cm]
\large
vorgelegt von

$for(author)$
$author$\\
$endfor$
$if(matrikelnummer)$
\small Matrikelnummer: $matrikelnummer$\\
$endif$
$if(semester)$
\small Semester: $semester$\\
$endif$
$if(abgabedatum)$
\small Abgabedatum: $abgabedatum$\\
$endif$

\large
\begin{tabular}{p{3cm}p{8cm}}\\
$if(erstgutachter)$
Erstgutachter: & \quad $erstgutachter$\\[1.2ex]
$endif$
$if(zweitgutachter)$
Zweitgutachter: & \quad $zweitgutachter$\\[1.2ex]
$endif$
$if(betreuer)$
Betreuer: & \quad $betreuer$\\
$endif$
$if(unternehmen)$
Unternehmen: & \quad $unternehmen$\\
$endif$
\end{tabular}
\end{center}

\begin{center}
\copyright\,\the\year
$if(email)$
\\ $email$
$endif$
\end{center}

\vspace{-0.5cm}
\singlespacing
\small
\noindent Dieses Werk einschließlich seiner Teile ist \textbf{urheberrechtlich geschützt}.
Jede Verwertung außerhalb der engen Grenzen des Urheberrechtgesetzes ist ohne Zustimmung des Autors unzulässig und strafbar.
Das gilt insbesondere für Vervielfältigungen, Übersetzungen, Mikroverfilmungen sowie die Einspeicherung und Verarbeitung in elektronischen Systemen.
\end{titlepage}
\cleardoublepage
\pagenumbering{Roman}
\onehalfspacing
\normalsize

% ================================================================ Abstract / Kurzdarstellung
$if(abstract)$
\section*{Abstract}
\label{sec:abstract}
$abstract$
$if(keywords)$

\subsection*{Schlagwörter}
$for(keywords)$$keywords$$sep$, $endfor$
$endif$
$endif$
$if(kurzfassung)$
\newpage
\section*{Kurzfassung}
\label{sec:kurzfassung}
$kurzfassung$
$endif$
$for(include-before)$
$include-before$
$endfor$
\cleardoublepage

$if(toc)$
\tableofcontents
$endif$

% ================================================================ Hauptteil
\mainmatter
\pagenumbering{arabic}
\setcounter{page}{1}

$body$

$for(include-after)$
$include-after$
$endfor$
\end{document}
```
