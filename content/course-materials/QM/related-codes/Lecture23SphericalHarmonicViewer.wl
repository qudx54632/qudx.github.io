(* ::Title:: *)
(* Lecture 22: interactive viewer for the angular eigenstates |l,m> *)
(*
   Run in Mathematica / Wolfram Desktop:

       Get["/absolute/path/to/Lecture22SphericalHarmonicViewer.wl"]
       SphericalHarmonicViewer[]

   For the angular eigenstate |l,m> the panel shows three things side by side:

     1. the surface whose radius is |Y_lm|^2 (or Re Y_lm, Im Y_lm),
        normalized so that every (l,m) fills the box the same way;
     2. the vector-model cone.  |L| = hbar Sqrt[l(l+1)] and L_z = hbar m
        fix the half-angle  theta = ArcCos[m/Sqrt[l(l+1)]];  the drawn cone
        has unit slant length, so its height is Cos[theta] and its radius
        Sin[theta] (m = 0 gives a flat disc, m = +-l gives a vertical arrow);
     3. the ladder of allowed m values for the chosen l, with the current
        m highlighted.

   Angular momenta are quoted in units of hbar.  The surface plot is
   normalized, so it shows the shape of |Y_lm| and not its absolute size.

   For the l = 1/2 rows of the lecture notes:  the orbital Y_lm is only
   defined for integer l, so this viewer starts at l = 0.  Half-integer
   angular momentum is spin and has no Y_lm.
*)

ClearAll[SphericalHarmonicViewer];

SphericalHarmonicViewer[] := DynamicModule[
  {mc, thC, rmax, rmax0, radial, shade, orbital, cone, tower, readout},

  Manipulate[

    (* keep m inside -l..l even if l is lowered after m was chosen *)
    mc = Clip[mm, {-l, l}];
    If[mc =!= mm, mm = mc];

    (* the angular function whose magnitude is plotted *)
    radial[th_, ph_] := Switch[mode,
      "|Y|^2", Abs[SphericalHarmonicY[l, mc, th, ph]]^2,
      "Re Y", Re[SphericalHarmonicY[l, mc, th, ph]],
      "Im Y", Im[SphericalHarmonicY[l, mc, th, ph]]
    ];

    (* normalize on a grid so that every (l,m) fills the box the same way.
       rmax0 = 0 means the plotted function vanishes identically, which
       happens for Im Y when m = 0: those harmonics are real. *)
    rmax0 = Max[Table[
        Abs[radial[th, ph]],
        {th, 0.001, Pi - 0.001, (Pi - 0.002)/40},
        {ph, 0., 2 Pi, 2 Pi/40}
      ]];
    rmax = If[rmax0 < 10^-12, 1., rmax0];

    (* sign of Re/Im is shown by colour; |Y|^2 is single-valued *)
    shade = Which[
      mode === "|Y|^2",
        Function[{x, y, z, th, ph, r}, RGBColor[0.35, 0.50, 0.78]],
      mode === "Re Y",
        Function[{x, y, z, th, ph, r},
          If[Re[SphericalHarmonicY[l, mc, th, ph]] >= 0,
            RGBColor[0.80, 0.28, 0.22], RGBColor[0.22, 0.42, 0.78]]],
      True,
        Function[{x, y, z, th, ph, r},
          If[Im[SphericalHarmonicY[l, mc, th, ph]] >= 0,
            RGBColor[0.80, 0.28, 0.22], RGBColor[0.22, 0.42, 0.78]]]
    ];

    orbital = Show[
      SphericalPlot3D[
        Abs[radial[\[Theta], \[Phi]]]/rmax,
        {\[Theta], 0, Pi}, {\[Phi], 0, 2 Pi},
        PlotPoints -> 48, MaxRecursion -> 1, Mesh -> None,
        Boxed -> False, Axes -> False, SphericalRegion -> True,
        ColorFunction -> shade, ColorFunctionScaling -> False,
        Lighting -> "Neutral", ImageSize -> 330
      ],
      Graphics3D[{
        GrayLevel[0.45], Thickness[0.004],
        Arrow[{{0, 0, -1.15}, {0, 0, 1.30}}],
        Text[Style["z", 12, Italic], {0, 0, 1.42}]
      }],
      PlotRange -> {{-1.05, 1.05}, {-1.05, 1.05}, {-1.10, 1.32}}
    ];

    (* half-angle of the vector-model cone; undefined for l = 0 *)
    thC = If[l == 0, 0., ArcCos[mc/Sqrt[l (l + 1)]]];

    cone = Graphics[{
      GrayLevel[0.6], Thickness[0.004],
      Line[{{0, -1.00}, {0, 1.28}}],
      Arrow[{{0, 1.28}, {0, 1.40}}],
      Text[Style["z", 11, Italic], {0.08, 1.36}],
      If[l == 0,
        {Black, Disk[{0, 0}, 0.06],
         Text[Style["|L| = 0", 10], {0.15, -0.22}, {-1, 0}]},
        Module[{h, R, ry},
          h = Cos[thC];
          R = Sin[thC];
          ry = 0.20 R + 0.015;
          Which[
            R < 0.03,
              {RGBColor[0.70, 0.18, 0.15], Thickness[0.007],
               Arrow[{{0, 0}, {0, 0.95 h}}],
               Text[Style["L", 11, Italic], {0.10, 0.75 h}]},
            h < 0.03,
              {FaceForm[GrayLevel[0.90]], EdgeForm[GrayLevel[0.35]],
               Disk[{0, 0}, {R, 0.20 R + 0.05}],
               RGBColor[0.70, 0.18, 0.15], Thickness[0.007],
               Arrow[{{0, 0}, {0.90 R, 0}}],
               Text[Style["L", 11, Italic], {0.72 R, 0.13}]},
            True,
              {FaceForm[GrayLevel[0.88]], EdgeForm[GrayLevel[0.35]],
               Polygon[{{0, 0}, {-R, h}, {R, h}}],
               FaceForm[GrayLevel[0.96]], Disk[{0, h}, {R, ry}],
               RGBColor[0.70, 0.18, 0.15], Thickness[0.007],
               Arrow[{{0, 0}, {0.92 R, 0.92 h}}],
               Text[Style["L", 11, Italic], {1.04 R, 0.90 h}]}
          ]
        ]
      ]
    },
    PlotRange -> {{-1.15, 1.15}, {-1.12, 1.48}}, ImageSize -> 200];

    tower = Graphics[{
      GrayLevel[0.6], Thickness[0.004],
      Line[{{-0.55, -0.95}, {-0.55, 1.18}}],
      Arrow[{{-0.55, 1.18}, {-0.55, 1.30}}],
      Text[Style["m", 11, Italic], {-0.46, 1.24}],
      Table[
        {If[k == mc, RGBColor[0.70, 0.18, 0.15], Black],
         Disk[{-0.20, If[l == 0, 0., 0.85 k/l]},
           If[k == mc, 0.075, 0.05]]},
        {k, -l, l}
      ],
      GrayLevel[0.35],
      Text[Style["l = " <> ToString[l], 11], {-0.20, -1.15}]
    },
    PlotRange -> {{-0.78, 0.30}, {-1.28, 1.40}}, ImageSize -> 120];

    readout = Framed[
      Row[{
        "|L|/\[HBar] = " <> ToString[NumberForm[N[Sqrt[l (l + 1)]], {4, 3}]],
        Spacer[16],
        "L_z/\[HBar] = " <> ToString[mc],
        Spacer[16],
        If[l == 0,
          "no cone",
          "\[Theta] = " <> ToString[NumberForm[N[thC/Degree], {4, 2}]] <> "\[Degree]"]
      }],
      Background -> Lighter[RGBColor[0.25, 0.45, 0.80], 0.90]];

    Column[{
      Style["Angular eigenstate  |" <> ToString[l] <> ", " <> ToString[mc] <> ">",
        14, Bold],
      Row[{
        Column[{Style["radius = " <> mode, 11, Bold], orbital},
          Alignment -> Center],
        Spacer[14],
        Column[{Style["vector model", 11, Bold], cone}, Alignment -> Center],
        Spacer[14],
        Column[{Style["m ladder", 11, Bold], tower}, Alignment -> Center]
      }, Alignment -> Top],
      readout
    }, Alignment -> Left, Spacings -> 0.6],

    {{l, 1, "quantum number l"}, {0, 1, 2, 3, 4}, ControlType -> SetterBar},
    Delimiter,
    {{mm, 0, "quantum number m"}, Dynamic[Range[-l, l]],
      ControlType -> SetterBar},
    Delimiter,
    {{mode, "|Y|^2", "plotted surface"}, {"|Y|^2", "Re Y", "Im Y"},
      ControlType -> SetterBar},
    ControlPlacement -> Right,
    SynchronousUpdating -> False,
    ContinuousAction -> False,
    SaveDefinitions -> True
  ]
]

(* Evaluate this after loading the file:  SphericalHarmonicViewer[]  *)
