(* ::Title:: *)
(* Lecture 15-16: interactive wave-packet and scattering simulation *)
(*
   Run in Mathematica / Wolfram Desktop:
       Get["/path/to/Lecture15WavePacketSimulation.wl"]
       WavePacketSimulation[]

   The code uses dimensionless units hbar = m = 1.  It displays:
     1. the potential, central energy, and packet energy band;
     2. a selected view of the wave function;
     3. the probability density.

   For a potential step or a finite square barrier, the wave packet is
   assembled from the exact stationary scattering states of each
   positive-k Fourier component.
*)

ClearAll[WavePacketSimulation];

WavePacketSimulation[] := DynamicModule[
  {measuredX = None},
  Manipulate[
    Module[
      {
        hbar = 1., m = 1., xmin = -12., xmax = 12., nx = 361,
        nk = 520, xs, potentialValues, energy, meanEnergy, energySpread,
        energyBand, deltaK, k0, q0, vScale, phaseVelocity, groupVelocity,
        incidentWaveNumber, motionSign, stepSense, scatteringSummary,
        incidentPotential, destinationPotential, presetButtons, boundaryLines,
        qOf, kOf, rLeft, tLeft, rRight, tRight,
        sinOverQ, barrierT, barrierR, barrierState, packetBarrier,
        freePacket, leftState, rightState, packetFromLeft,
        packetFromRight, psiValues, probability, viewValues, viewStyles,
        selectedViews,
        waveRange, probRange, potentialRange,
        reflection = Indeterminate, transmission = Indeterminate,
        measurementButton, measurementLabel, ks, qs, dk, dq,
        xLabel, packetWarning, validRight, energyEpilog, energySummary,
        velocitySummary, markerEpilog
      },

      (* The left potential is fixed at zero; v0 is the signed potential
         on the right.  Thus v0 > 0 is a step up as x increases, while
         v0 < 0 is a step down. *)
      vScale = 2. m v0/hbar^2;
      (* In free-particle mode, this option isolates the non-moving
         Gaussian packet: k0 = 0 while its finite momentum spread remains. *)
      energy = If[system == "Free particle" && zeroMomentum, 0., e0];
      (* sigma is the initial position standard deviation.  A finite
         Gaussian packet has a momentum and energy spread. *)
      deltaK = If[waveForm == "Wave packet", 1./(2. sigma), 0.];
      k0 = Sqrt[2. m energy]/hbar;
      qOf[k_?NumericQ] := Sqrt[k^2 - vScale + 0. I];
      kOf[q_?NumericQ] := Sqrt[q^2 + vScale + 0. I];
      q0 = qOf[k0];
      validRight = energy > v0;

      (* Use the wave number and velocity in the incident region. *)
      incidentWaveNumber = If[
        system == "Potential step" && direction == "From right" && validRight,
        Re[q0], k0];
      motionSign = If[
        system == "Potential step" && direction == "From right", -1., 1.];
      phaseVelocity = motionSign hbar incidentWaveNumber/(2. m);
      groupVelocity = motionSign hbar incidentWaveNumber/m;
      meanEnergy = If[waveForm == "Wave packet",
        energy + hbar^2/(8. m sigma^2), energy];
      energySpread = If[waveForm == "Wave packet",
        hbar^2/m Sqrt[incidentWaveNumber^2 deltaK^2 + deltaK^4/2], 0.];
      energyBand = If[waveForm == "Wave packet",
        {Max[0., meanEnergy - 2. energySpread],
          meanEnergy + 2. energySpread},
        {energy, energy}];

      incidentPotential = If[direction == "From left", 0., v0];
      destinationPotential = If[direction == "From left", v0, 0.];
      stepSense = Which[
        Abs[v0] < 10^-10, "flat",
        destinationPotential > incidentPotential, "uphill",
        True, "downhill"];
      scatteringSummary = Switch[system,
        "Potential step",
          Row[{Style["Step scattering: " <> stepSense, Bold],
            "    V_left = 0,  V_right = ", NumberForm[v0, {4, 2}],
            "    incident ", ToLowerCase[direction],
            "    E0 ", If[energy > destinationPotential, ">", "<="],
            " V_destination"}],
        "Finite barrier",
          Row[{Style[If[v0 >= 0., "Finite barrier", "Finite well"], Bold],
            "    V0 = ", NumberForm[v0, {4, 2}],
            "    L = ", NumberForm[barrierWidth, {4, 2}],
            "    ", If[energy < v0, "tunneling: E0 < V0",
              "above barrier: E0 > V0"]}],
        _, Nothing];

      rLeft[k_?NumericQ] := Module[{q = qOf[k]}, (k - q)/(k + q)];
      tLeft[k_?NumericQ] := Module[{q = qOf[k]}, 2. k/(k + q)];
      rRight[q_?NumericQ] := Module[{k = kOf[q]}, (q - k)/(q + k)];
      tRight[q_?NumericQ] := Module[{k = kOf[q]}, 2. q/(q + k)];

      (* Exact amplitudes for a finite barrier on 0 < x < L.  sinOverQ
         keeps the formulas finite at the threshold q = 0. *)
      sinOverQ[q_?NumericQ, z_?NumericQ] :=
        If[Abs[q] < 10^-8, z, Sin[q z]/q];
      barrierT[k_?NumericQ] := Module[{q = qOf[k], denominator},
        denominator = Cos[q barrierWidth] -
          I (k^2 + q^2)/(2. k) sinOverQ[q, barrierWidth];
        Exp[-I k barrierWidth]/denominator
      ];
      barrierR[k_?NumericQ] := Module[{q = qOf[k], t = barrierT[k]},
        t Exp[I k barrierWidth] *
          (Cos[q barrierWidth] - I k sinOverQ[q, barrierWidth]) - 1.
      ];

      (* Free Gaussian with spatial standard deviation sigma. *)
      freePacket[x_?NumericQ, tt_?NumericQ] := Module[
        {d, xc},
        d = 1. + I hbar tt/(2. m sigma^2);
        xc = x0 + hbar k0 tt/m;
        (1./(2. Pi sigma^2))^(1./4)/Sqrt[d] *
          Exp[-(x - xc)^2/(4. sigma^2 d) +
            I k0 (x - x0) - I hbar k0^2 tt/(2. m)]
      ];

      (* Stationary scattering states, normalized to unit incident amplitude. *)
      leftState[x_?NumericQ, kvals_List, tt_?NumericQ] := Module[
        {qvals = qOf /@ kvals, rvals = rLeft /@ kvals,
          tvals = tLeft /@ kvals, evals},
        evals = hbar^2 kvals^2/(2. m);
        If[x < 0.,
          (Exp[I kvals x] + rvals Exp[-I kvals x]) *
            Exp[-I evals tt/hbar],
          tvals Exp[I qvals x] * Exp[-I evals tt/hbar]
        ]
      ];

      rightState[x_?NumericQ, qvals_List, tt_?NumericQ] := Module[
        {kvals = kOf /@ qvals, rvals = rRight /@ qvals,
          tvals = tRight /@ qvals, evals},
        evals = hbar^2 (qvals^2 + vScale)/(2. m);
        If[x > 0.,
          (Exp[-I qvals x] + rvals Exp[I qvals x]) *
            Exp[-I evals tt/hbar],
          tvals Exp[-I kvals x] * Exp[-I evals tt/hbar]
        ]
      ];

      barrierState[x_?NumericQ, kvals_List, tt_?NumericQ] := Module[
        {qvals = qOf /@ kvals, tvals = barrierT /@ kvals,
          rvals = barrierR /@ kvals, evals, spatial},
        evals = hbar^2 kvals^2/(2. m);
        spatial = Which[
          x < 0., Exp[I kvals x] + rvals Exp[-I kvals x],
          x <= barrierWidth,
            MapThread[#1 Exp[I #2 barrierWidth] *
              (Cos[#3 (x - barrierWidth)] +
                I #2 sinOverQ[#3, x - barrierWidth]) &,
              {tvals, kvals, qvals}],
          True, tvals Exp[I kvals x]
        ];
        spatial Exp[-I evals tt/hbar]
      ];

      (* Positive-k packet incident from the left. *)
      packetFromLeft[tt_?NumericQ] := Module[
        {kmin, kmax, a, norm},
        kmin = Max[0., k0 - 5./sigma];
        kmax = k0 + 5./sigma;
        ks = Subdivide[kmin, kmax, nk];
        dk = (kmax - kmin)/nk;
        a = (2. sigma^2/Pi)^(1./4) Exp[-sigma^2 (ks - k0)^2 -
            I (ks - k0) x0];
        norm = Sqrt[Total[Abs[a]^2] dk];
        a = a/norm;
        Table[Total[a leftState[x, ks, tt]] dk/Sqrt[2. Pi], {x, xs}]
      ];

      (* Positive-q packet incident from the right.  It is available only
         when the right-hand region supports a propagating incoming wave. *)
      packetFromRight[tt_?NumericQ] := If[!validRight,
        ConstantArray[0. + 0. I, Length[xs]],
        Module[{qmin, qmax, a, norm},
          q0 = Sqrt[2. m (energy - v0)]/hbar;
          qmin = Max[0., q0 - 5./sigma];
          qmax = q0 + 5./sigma;
          qs = Subdivide[qmin, qmax, nk];
          dq = (qmax - qmin)/nk;
          a = (2. sigma^2/Pi)^(1./4) Exp[-sigma^2 (qs - q0)^2 +
              I (qs - q0) x0];
          norm = Sqrt[Total[Abs[a]^2] dq];
          a = a/norm;
          Table[Total[a rightState[x, qs, tt]] dq/Sqrt[2. Pi], {x, xs}]
        ]
      ];

      (* Packet incident from the left on a finite square barrier. *)
      packetBarrier[tt_?NumericQ] := Module[
        {kmin, kmax, a, norm, qvals, tvals, rvals, evals, timePhase,
          spatial},
        kmin = Max[10^-5, k0 - 5./sigma];
        kmax = k0 + 5./sigma;
        ks = Subdivide[kmin, kmax, nk];
        dk = (kmax - kmin)/nk;
        a = (2. sigma^2/Pi)^(1./4) Exp[-sigma^2 (ks - k0)^2 -
            I (ks - k0) x0];
        norm = Sqrt[Total[Abs[a]^2] dk];
        a = a/norm;
        qvals = qOf /@ ks;
        tvals = barrierT /@ ks;
        rvals = barrierR /@ ks;
        evals = hbar^2 ks^2/(2. m);
        timePhase = Exp[-I evals tt/hbar];
        Table[
          spatial = Which[
            x < 0., Exp[I ks x] + rvals Exp[-I ks x],
            x <= barrierWidth,
              MapThread[#1 Exp[I #2 barrierWidth] *
                (Cos[#3 (x - barrierWidth)] +
                  I #2 sinOverQ[#3, x - barrierWidth]) &,
                {tvals, ks, qvals}],
            True, tvals Exp[I ks x]
          ];
          Total[a spatial timePhase] dk/Sqrt[2. Pi],
          {x, xs}]
      ];

      xs = Subdivide[xmin, xmax, nx];
      potentialValues = Switch[system,
        "Free particle", ConstantArray[0., Length[xs]],
        "Potential step", If[# < 0., 0., v0] & /@ xs,
        "Finite barrier",
          If[0. <= # <= barrierWidth, v0, 0.] & /@ xs
      ];

      (* Select free or step dynamics and wave packet or plane wave. *)
      psiValues = Which[
        system == "Free particle" && waveForm == "Wave packet",
          freePacket[#, time] & /@ xs,
        system == "Free particle" && waveForm == "Plane wave",
          Exp[I (k0 xs - energy time/hbar)],
        system == "Potential step" && direction == "From left" &&
            waveForm == "Wave packet",
          packetFromLeft[time],
        system == "Potential step" && direction == "From left" &&
            waveForm == "Plane wave",
          leftState[#, {k0}, time][[1]] & /@ xs,
        system == "Potential step" && direction == "From right" &&
            waveForm == "Wave packet",
          packetFromRight[time],
        system == "Potential step" && direction == "From right" &&
            waveForm == "Plane wave" && validRight,
          rightState[#, {Sqrt[2. m (energy - v0)]/hbar}, time][[1]] & /@ xs,
        system == "Finite barrier" && waveForm == "Wave packet",
          packetBarrier[time],
        system == "Finite barrier" && waveForm == "Plane wave",
          barrierState[#, {k0}, time][[1]] & /@ xs,
        True,
          ConstantArray[0. + 0. I, Length[xs]]
      ];

      probability = Chop[Abs[psiValues]^2];
      selectedViews = If[waveViews === {}, {"Magnitude"}, waveViews];
      viewValues = (Switch[#,
          "Magnitude", Abs[psiValues],
          "Real part", Re[psiValues],
          "Imaginary part", Im[psiValues],
          "Phase", Arg[psiValues]] &) /@ selectedViews;
      viewStyles = (Switch[#,
          "Magnitude", Directive[Blue, Thick],
          "Real part", Directive[Brown, Thick],
          "Imaginary part", Directive[Purple, Thick],
          "Phase", Directive[Orange, Thick]] &) /@ selectedViews;

      (* Flux ratios at the central energy E0.  A finite packet contains a
         range of energies, so these are not integrated packet weights. *)
      If[system == "Potential step" && direction == "From left",
        reflection = Abs[rLeft[k0]]^2;
        transmission = If[Abs[Im[q0]] < 10^-8,
          Re[q0/k0 Abs[tLeft[k0]]^2], 0.]
      ];
      If[system == "Potential step" && direction == "From right" && validRight,
        q0 = Sqrt[2. m (energy - v0)]/hbar;
        reflection = Abs[rRight[q0]]^2;
        transmission = Re[k0/q0 Abs[tRight[q0]]^2]
      ];
      If[system == "Finite barrier",
        reflection = Abs[barrierR[k0]]^2;
        transmission = Abs[barrierT[k0]]^2
      ];

      potentialRange = {
        Min[-0.5, Min[potentialValues] - 0.2],
        Max[energy + 0.5, meanEnergy + 0.2, energyBand[[2]] + 0.2,
          Max[potentialValues] + 0.2]
      };
      probRange = {0., Max[0.05, 1.1 Max[probability]]};
      waveRange = If[Length[selectedViews] == 1 &&
          First[selectedViews] == "Phase", {-Pi, Pi}, Automatic];
      xLabel = Switch[system,
        "Free particle", "free particle",
        "Potential step", "potential step",
        "Finite barrier", "finite square barrier"];
      packetWarning = Which[
        system == "Potential step" && direction == "From right" && !validRight,
          "Right incidence requires central E0 > V_R.",
        system == "Finite barrier" && direction == "From right",
          "Finite-barrier examples use incidence from the left.",
        True, ""];

      presetButtons = Switch[system,
        "Potential step",
        Column[{
          Row[{
            Style["Demonstration presets: ", Bold],
            Button["Uphill: E < V_R",
              (direction = "From left"; v0 = 0.75; e0 = 0.30;
                sigma = 2.4; x0 = -6.; time = 0.;
                waveForm = "Wave packet";
                waveViews = {"Magnitude", "Real part"};
                showEnergy = True; showRT = True; measuredX = None),
              Method -> "Queued"],
            Spacer[8],
            Button["Uphill: E > V_R",
              (direction = "From left"; v0 = 0.75; e0 = 1.30;
                sigma = 3.2; x0 = -6.; time = 0.;
                waveForm = "Wave packet";
                waveViews = {"Magnitude", "Real part"};
                showEnergy = True; showRT = True; measuredX = None),
              Method -> "Queued"],
            Spacer[8],
            Button["Downhill",
              (direction = "From left"; v0 = -0.75; e0 = 0.55;
                sigma = 1.8; x0 = -4.; time = 0.;
                waveForm = "Wave packet";
                waveViews = {"Magnitude", "Real part"};
                showEnergy = True; showRT = True; measuredX = None),
              Method -> "Queued"]
          }],
          Style["Compare the propagating uphill and downhill presets: the wave numbers are exchanged, so R and T are the same.",
            Darker[Red], 11]
        }, Spacings -> 0.35],
        "Finite barrier",
        Column[{
          Row[{
            Style["Finite-barrier examples: ", Bold],
            Button["Tunneling: E < V0",
              (direction = "From left"; v0 = 0.75; barrierWidth = 2.5;
                e0 = 0.30; sigma = 2.4; x0 = -6.; time = 0.;
                waveForm = "Wave packet";
                waveViews = {"Magnitude", "Real part"};
                showEnergy = True; showRT = True; measuredX = None),
              Method -> "Queued"],
            Spacer[8],
            Button["Resonance: E > V0",
              (direction = "From left"; v0 = 0.75; barrierWidth = 3.;
                e0 = 0.75 + Pi^2/18.; sigma = 3.2; x0 = -6.; time = 0.;
                waveForm = "Wave packet";
                waveViews = {"Magnitude", "Real part"};
                showEnergy = True; showRT = True; measuredX = None),
              Method -> "Queued"]
          }],
          Style["At the resonance preset, q L = Pi and the central-energy prediction is T(E0) = 1. A finite packet also contains nearby nonresonant energies.",
            Darker[Red], 11]
        }, Spacings -> 0.35],
        _, Nothing];

      energyEpilog = If[showEnergy,
        Join[
          If[waveForm == "Wave packet",
            {Directive[Green, Opacity[.10]],
              Rectangle[{xmin, energyBand[[1]]},
                {xmax, energyBand[[2]]}]},
            {}],
          {Directive[RGBColor[0., 0.28, 0.],
              Dashing[{0.045, 0.02}], AbsoluteThickness[3]],
            Line[{{xmin, energy}, {xmax, energy}}],
            Text[Style["E0", RGBColor[0., 0.28, 0.], 12, Bold,
                Background -> White],
              {xmax - 0.45, energy}, {-1, -1}]},
          If[waveForm == "Wave packet",
            {Directive[Dotted, Orange],
              Line[{{xmin, meanEnergy}, {xmax, meanEnergy}}]},
            {}]],
        {}];
      energySummary = If[waveForm == "Wave packet",
        Column[{
          Row[{"Central E0 = ", NumberForm[energy, {4, 3}],
            "    packet mean <H> = ", NumberForm[meanEnergy, {4, 3}],
            "    Delta E = ", NumberForm[energySpread, {4, 3}]}],
          Style["Green band = <H> +/- 2 Delta E; nominal width 4 Delta E (clipped at E = 0 if needed)",
            Darker[Green, 0.65], 11, Bold]
        }],
        Row[{"Plane-wave energy E0 = ", NumberForm[energy, {4, 3}]}]];
      velocitySummary = Row[{"Phase velocity vp = ",
        NumberForm[phaseVelocity, {4, 3}],
        "    group velocity vg = ", NumberForm[groupVelocity, {4, 3}],
        "    (vg = 2 vp)"}];
      markerEpilog = If[NumericQ[measuredX],
        {Directive[Red, Dashed, Thick], InfiniteLine[{measuredX, 0.}, {0., 1.}]}, {}];
      boundaryLines = If[system == "Finite barrier",
        {Directive[Gray, Dashed],
          Line[{{0., potentialRange[[1]]}, {0., potentialRange[[2]]}}],
          Line[{{barrierWidth, potentialRange[[1]]},
            {barrierWidth, potentialRange[[2]]}}]},
        {Directive[Gray, Dashed],
          Line[{{0., potentialRange[[1]]}, {0., potentialRange[[2]]}}]}];

      measurementButton = With[
        {gridNow = xs, probNow = Clip[Re[probability], {0., Infinity}]},
        Button["Make quantum measurement",
          If[Total[probNow] > 0., measuredX = RandomChoice[probNow -> gridNow]],
          Method -> "Queued"]
      ];
      measurementLabel = Dynamic[
        If[NumericQ[measuredX],
          Row[{"Measured position: ", NumberForm[measuredX, {4, 2}]}],
          "No measurement made"]
      ];

      Column[{
        Row[{Style["Model: " <> xLabel, Bold], Spacer[15],
          Style[packetWarning, Red]}],
        scatteringSummary,
        presetButtons,
        Framed[energySummary, Background -> Lighter[Blue, .9]],
        Framed[velocitySummary, Background -> Lighter[Orange, .9]],
        Grid[{
          {"Potential and energy",
            ListLinePlot[Transpose[{xs, potentialValues}],
              PlotRange -> {{xmin, xmax}, potentialRange},
              Frame -> True, FrameLabel -> {"Position x", "Energy"},
              PlotStyle -> Directive[Purple, Thick],
              Epilog -> Join[energyEpilog, boundaryLines], ImageSize -> 560]},
          {"Wave function",
            ListLinePlot[(Transpose[{xs, #}] &) /@ viewValues,
              PlotRange -> {{xmin, xmax}, waveRange},
              Frame -> True, FrameLabel -> {"Position x", "Wave function"},
              PlotStyle -> viewStyles,
              PlotLegends -> Placed[selectedViews, Above],
              Epilog -> markerEpilog, ImageSize -> 560]},
          {"Probability density",
            ListLinePlot[Transpose[{xs, probability}],
              PlotRange -> {{xmin, xmax}, probRange}, 
              Frame -> True, FrameLabel -> {"Position x", "Probability density"},
              PlotStyle -> Directive[Black, Thick],
              Epilog -> markerEpilog, ImageSize -> 560]}
        }, Alignment -> {Left, Center}],
        Row[{measurementButton, Spacer[10],
          Button["Clear measurement", measuredX = None],
          Spacer[15], measurementLabel}],
        If[showRT && MemberQ[{"Potential step", "Finite barrier"}, system],
          Framed[Row[{"At central E0:  ", "R = ", NumberForm[reflection, {4, 3}],
            "    T = ", NumberForm[transmission, {4, 3}],
            "    R + T = ", NumberForm[reflection + transmission, {4, 3}]}],
            Background -> Lighter[Yellow, .85]],
          Nothing]
      }, Spacings -> 0.7]
    ],

    {{system, "Potential step", "System"},
      {"Free particle", "Potential step", "Finite barrier"},
      ControlType -> PopupMenu},
    {{waveForm, "Wave packet", "Electron wave function form"},
      {"Wave packet", "Plane wave"}, ControlType -> PopupMenu},
    {{waveViews, {"Magnitude"}, "Wave-function views"},
      {"Real part", "Imaginary part", "Magnitude", "Phase"},
      ControlType -> CheckboxBar},
    Delimiter,
    {{direction, "From left", "Direction of incoming wave"},
      {"From left", "From right"}, ControlType -> PopupMenu},
    {{e0, 0.55, "Central energy E0"}, 0.05, 1.5, 0.05,
      Appearance -> "Labeled"},
    {{zeroMomentum, False, "Zero central momentum (free particle only)"},
      {True, False}},
    {{v0, 0.75, "Potential value V0"}, -1., 1.2, 0.05,
      Appearance -> "Labeled"},
    {{barrierWidth, 2.5, "Barrier width L"}, 0.5, 6., 0.1,
      Appearance -> "Labeled"},
    {{sigma, 1.2, "Initial width sigma"}, 0.5, 3.2, 0.1,
      Appearance -> "Labeled"},
    {{x0, -4., "Initial position x0"}, -8., 8., 0.2,
      Appearance -> "Labeled"},
    {{time, 0., "Time"}, 0., 16., 0.1,
      Appearance -> "Labeled", AnimationRate -> 0.25},
    Delimiter,
    {{showEnergy, True, "Show energy band"}, {True, False}},
    {{showRT, True, "Show R and T"}, {True, False}},
    ControlPlacement -> Right,
    SynchronousUpdating -> False,
    SaveDefinitions -> True
  ]
]

(* Evaluate this after loading the file:  WavePacketSimulation[]  *)
