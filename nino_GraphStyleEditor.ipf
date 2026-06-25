#pragma rtGlobals=3
#pragma hide=1

#include <SaveRestoreWindowCoords>

// ==========================================================
// Graph Style Editor
// ==========================================================
// Opens a panel for editing the active graph window.
// - graph window name
// - trace order, type, color, show/hide
// - common bottom/left axis settings

Menu "Style"
    "Graph Style Editor/G", ShowGraphStyleEditor()
End

Macro ShowGraphStyleEditor()
    GSE_ClearTraceHighlight()
    DoWindow GraphStyleEditor
    if (V_flag)
        WC_WindowCoordinatesSave("GraphStyleEditor")
    endif
    DoWindow/K GraphStyleEditor
    String initialGraphName = GSE_TopGraphName()
    String panelRect = GSE_PanelRectNextToGraph(initialGraphName)
    Execute ("NewPanel/K=1/W=" + panelRect + "/N=GraphStyleEditor as \"Graph Style Editor\"")
    WC_WindowCoordinatesRestore("GraphStyleEditor")
    SetWindow GraphStyleEditor, hook(GSECoords)=WC_WindowCoordinatesNamedHook

        GSE_PreparePackage()
        Variable leftCollapsed = GSE_GetLeftCollapsed()
        Variable rightCollapsed = GSE_GetRightCollapsed()
        Variable foldX = leftCollapsed ? 8 : 704

    if (!leftCollapsed)
        Button btn_refresh, pos={8,8}, size={96,28}, title="Snap", proc=GSE_RefreshButton
        Button btn_refresh, fSize=13, fStyle=1, fColor=(60928,60928,60928)
        Button btn_apply, pos={108,8}, size={96,28}, title="Apply", proc=GSE_ApplyButton
        Button btn_apply, fSize=13, fStyle=1, fColor=(49152,65535,49152)
        Button btn_revert, pos={208,8}, size={96,28}, title="Revert", proc=GSE_RevertButton
        Button btn_revert, fSize=13, fStyle=1, fColor=(65535,57344,49152)

        Button btn_removeHidden, pos={314,8}, size={104,28}, title="Remove Hidden", proc=GSE_RemoveHiddenButton
        Button btn_removeHidden, fSize=11
        SetVariable sv_graphName, pos={440,11}, size={250,22}, title="Graph name", value=_STR:""
        SetVariable sv_graphName, fSize=12
    endif

        CheckBox ck_editExpand, pos={foldX,15}, size={16,14}, proc=GSE_EditExpandProc, title=""
        CheckBox ck_editExpand, value=!leftCollapsed, mode=2
        TitleBox tb_editExpand, pos={foldX + 18,12}, size={28,18}, title="Edit", frame=0, fSize=11
        CheckBox ck_graphExpand, pos={foldX + 58,15}, size={16,14}, proc=GSE_GraphExpandProc, title=""
        CheckBox ck_graphExpand, value=!rightCollapsed, mode=2
        TitleBox tb_graphExpand, pos={foldX + 76,12}, size={42,18}, title="Graphs", frame=0, fSize=11

    if (!rightCollapsed)
        GroupBox gb_graphs, pos={826,8}, size={336,582}, title="Graphs"
        GroupBox gb_graphs, fSize=13, fStyle=1
        SetVariable sv_graphFilter, pos={838,26}, size={312,22}, title="Filter", value=_STR:"", proc=GSE_GraphFilterSetVar
        SetVariable sv_graphFilter, fSize=11
        CheckBox cb_graphAutoShow, pos={838,54}, title="Auto Show", value=1
        CheckBox cb_graphAutoShow, fSize=11
        Button btn_graphShowAll, pos={936,50}, size={86,22}, title="Show All", proc=GSE_GraphShowAllButton
        Button btn_graphShowAll, fSize=11
        Button btn_graphHideAll, pos={1032,50}, size={86,22}, title="Hide All", proc=GSE_GraphHideAllButton
        Button btn_graphHideAll, fSize=11
        ListBox lb_graphs, pos={838,82}, size={312,492}, proc=GSE_GraphListBoxProc
        ListBox lb_graphs, fSize=11, mode=6, special={1,0,1}
    endif

    if (!leftCollapsed)
        GroupBox gb_axes, pos={6,48}, size={808,180}, title="Axis"
        GroupBox gb_axes, fSize=13, fStyle=1
        SetVariable sv_bottomLabel, pos={18,72}, size={305,22}, title="Bottom label", value=_STR:""
        SetVariable sv_bottomLabel, fSize=12
        SetVariable sv_leftLabel, pos={334,72}, size={305,22}, title="Left label", value=_STR:""
        SetVariable sv_leftLabel, fSize=12
        SetVariable sv_labelFontSize, pos={650,72}, size={146,22}, title="Label font", value=_NUM:16
        SetVariable sv_labelFontSize, fSize=12
        TitleBox tb_labelHelp, pos={18,98}, size={640,20}, title="Label markup: *{italic}, ^{sup}, _{sub}"
        TitleBox tb_labelHelp, frame=0, fSize=11, fColor=(26214,26214,26214)
        TitleBox tb_bottomRange, pos={18,128}, size={88,20}, title="Bottom range"
        TitleBox tb_bottomRange, frame=0, fSize=12
        SetVariable sv_bottomMin, pos={110,124}, size={76,22}, title="", value=_NUM:0
        SetVariable sv_bottomMin, fSize=12
        TitleBox tb_bottomRangeSep, pos={190,128}, size={12,20}, title="~"
        TitleBox tb_bottomRangeSep, frame=0, fSize=12
        SetVariable sv_bottomMax, pos={204,124}, size={76,22}, title="", value=_NUM:1
        SetVariable sv_bottomMax, fSize=12
        SetVariable sv_bottomTicks, pos={300,124}, size={110,22}, title="Ticks", value=_NUM:5
        SetVariable sv_bottomTicks, fSize=12
        TitleBox tb_leftRange, pos={18,156}, size={72,20}, title="Left range"
        TitleBox tb_leftRange, frame=0, fSize=12
        SetVariable sv_leftMin, pos={110,152}, size={76,22}, title="", value=_NUM:0
        SetVariable sv_leftMin, fSize=12
        TitleBox tb_leftRangeSep, pos={190,156}, size={12,20}, title="~"
        TitleBox tb_leftRangeSep, frame=0, fSize=12
        SetVariable sv_leftMax, pos={204,152}, size={76,22}, title="", value=_NUM:1
        SetVariable sv_leftMax, fSize=12
        SetVariable sv_leftTicks, pos={300,152}, size={110,22}, title="Ticks", value=_NUM:5
        SetVariable sv_leftTicks, fSize=12
        PopupMenu pm_bottomLabelOption, pos={440,124}, size={130,22}, title="Bottom label", value=#"\"On;Off\"", mode=1
        PopupMenu pm_bottomLabelOption, fSize=12
        PopupMenu pm_leftLabelOption, pos={440,152}, size={110,22}, title="Left label", value=#"\"On;Off\"", mode=1
        PopupMenu pm_leftLabelOption, fSize=12
        CheckBox cb_bottomTicks, pos={590,126}, title="Bottom ticks + labels", value=1
        CheckBox cb_bottomTicks, fSize=12
        CheckBox cb_leftTicks, pos={590,154}, title="Left ticks + labels", value=1
        CheckBox cb_leftTicks, fSize=12
        TitleBox tb_graphSize, pos={18,184}, size={82,20}, title="Graph size"
        TitleBox tb_graphSize, frame=0, fSize=12
        SetVariable sv_graphWidthCm, pos={110,180}, size={132,22}, title="Width cm", value=_NUM:0
        SetVariable sv_graphWidthCm, fSize=12
        SetVariable sv_graphHeightCm, pos={260,180}, size={138,22}, title="Height cm", value=_NUM:0
        SetVariable sv_graphHeightCm, fSize=12
        CheckBox cb_axisStandoff, pos={420,182}, title="Standoff", value=1
        CheckBox cb_axisStandoff, fSize=12

        GroupBox gb_traces, pos={6,232}, size={808,358}, title="Traces"
        GroupBox gb_traces, fSize=13, fStyle=1
        ListBox lb_traces, pos={18,252}, size={520,320}, proc=GSE_TraceListBoxProc
        ListBox lb_traces, fSize=11, mode=4, userColumnResize=1, widths={0,390,78,50}
        GroupBox gb_selectedTrace, pos={548,252}, size={254,320}, title="Selected trace"
        GroupBox gb_selectedTrace, fSize=12, fStyle=1
        CheckBox cb_traceVisible, pos={560,274}, title="Show", value=1, proc=GSE_SelectedVisibleCheck
        CheckBox cb_traceVisible, fSize=12
        CheckBox cb_applyType, pos={560,304}, title="Apply type", value=1, proc=GSE_ApplyTypeCheck
        CheckBox cb_applyType, fSize=12
        PopupMenu pm_selectedMode, pos={660,302}, size={130,22}, title="", value=#"\"Line;Bar;Dot;Marker;Line+Marker\"", proc=GSE_SelectedModePopup
        PopupMenu pm_selectedMode, fSize=12
        PopupMenu pm_selectedColor, pos={560,334}, size={118,22}, title="Color", value=#"\"*COLORPOP*\"", proc=GSE_SelectedColorPopup
        PopupMenu pm_selectedColor, fSize=12
        PopupMenu pm_selectedMarker, pos={560,368}, size={164,22}, title="Marker", value=#"\"*MARKERPOP*\"", proc=GSE_SelectedMarkerPopup
        PopupMenu pm_selectedMarker, fSize=12
        SetVariable sv_markerSize, pos={730,368}, size={60,22}, title="Size", value=_NUM:5, proc=GSE_SelectedMarkerSize
        SetVariable sv_markerSize, fSize=12
        PopupMenu pm_selectedLineStyle, pos={560,398}, size={164,22}, title="Line style", value=#"\"*LINESTYLEPOP*\"", proc=GSE_SelectedLineStylePopup
        PopupMenu pm_selectedLineStyle, fSize=12
        SetVariable sv_markerThick, pos={560,428}, size={126,22}, title="Thick", value=_NUM:1, proc=GSE_SelectedMarkerThick
        SetVariable sv_markerThick, fSize=12
        SetVariable sv_traceXScale, pos={560,458}, size={108,22}, title="X mult", value=_NUM:1, proc=GSE_SelectedTraceXScale
        SetVariable sv_traceXScale, fSize=12
        SetVariable sv_traceYScale, pos={676,458}, size={108,22}, title="Y mult", value=_NUM:1, proc=GSE_SelectedTraceYScale
        SetVariable sv_traceYScale, fSize=12
        Button btn_traceUp, pos={580,506}, size={72,24}, title="Up", proc=GSE_TraceUpButton
        Button btn_traceUp, fSize=12
        Button btn_traceDown, pos={660,506}, size={72,24}, title="Down", proc=GSE_TraceDownButton
        Button btn_traceDown, fSize=12
        SetVariable sv_thinStep, pos={560,540}, size={126,22}, title="Thin step", value=_NUM:4
        SetVariable sv_thinStep, fSize=12
    Button btn_thinTrace, pos={696,540}, size={64,24}, title="Thin", proc=GSE_ThinTraceButton
    Button btn_thinTrace, fSize=12
    endif

    GSE_ResizeForFold("GraphStyleEditor")
    GSE_ApplyFoldLayout()
    GSE_RefreshPanel()
End

Function/S GSE_PanelRectNextToGraph(winName_)
    String winName_

    Variable left = 80
    Variable top = 80
    Variable width = 1170
    Variable height = 600

    if (strlen(winName_) > 0)
        GetWindow $winName_, wsize
        if (V_Flag == 0)
            left = V_right + 12
            top = V_top
        endif
    endif

    return "(" + num2str(left) + "," + num2str(top) + "," + num2str(left + width) + "," + num2str(top + height) + ")"
End

Function GSE_RefreshButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_RefreshPanel()
    return 0
End

Function GSE_ApplyButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_ApplyPanel()
    return 0
End

Function GSE_RevertButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_RevertToSnapshot()
    return 0
End

Function GSE_RemoveHiddenButton(ctrlName) : ButtonControl
    String ctrlName

    String winName_ = GSE_GetTargetGraph()
    if (strlen(winName_) == 0)
        DoAlert 0, "No target graph. Activate a graph and press Snap."
        return 1
    endif

    GSE_ClearTraceHighlight()
    DoWindow/F $winName_
    RemoveHiddenTracesFromGraph()
    GSE_AcquireGraphSettings(winName_, 0)
    DoWindow/F GraphStyleEditor
    return 0
End

Function GSE_EditExpandProc(cba) : CheckBoxControl
    STRUCT WMCheckboxAction &cba

    switch (cba.eventCode)
        case 2:
            GSE_PreparePackage()
            NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
            NVAR rightCollapsed = root:Packages:GSE:GSE_RightCollapsed
            WC_WindowCoordinatesSave(cba.win)
            leftCollapsed = cba.checked == 0
            Execute "ShowGraphStyleEditor()"
            break
    endswitch
    return 0
End

Function GSE_GraphExpandProc(cba) : CheckBoxControl
    STRUCT WMCheckboxAction &cba

    switch (cba.eventCode)
        case 2:
            GSE_PreparePackage()
            NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
            NVAR rightCollapsed = root:Packages:GSE:GSE_RightCollapsed
            WC_WindowCoordinatesSave(cba.win)
            rightCollapsed = cba.checked == 0
            Execute "ShowGraphStyleEditor()"
            break
    endswitch
    return 0
End

Function GSE_ResizeForFold(win)
    String win

    GSE_PreparePackage()
    NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
    NVAR rightCollapsed = root:Packages:GSE:GSE_RightCollapsed

    if (!leftCollapsed && !rightCollapsed)
        return 0
    endif

    Variable panelWidth = GSE_TargetPanelWidth(leftCollapsed, rightCollapsed)
    Variable panelHeight = GSE_CurrentPanelHeight(win, 600)
    Variable widthPoints = panelWidth * PanelResolution(win) / ScreenResolution
    Variable heightPoints = panelHeight * PanelResolution(win) / ScreenResolution

    SetWindow $win sizeLimit={0,0,Inf,Inf}
    GetWindow $win, wsize
    if (V_Flag == 0)
        MoveWindow/W=$win V_left, V_top, V_left + widthPoints, V_top + heightPoints
    endif
    SetWindow $win sizeLimit={widthPoints,heightPoints,Inf,Inf}
End

Function GSE_CurrentPanelHeight(win, defaultHeight)
    String win
    Variable defaultHeight

    GetWindow $win, wsize
    if (V_Flag == 0)
        Variable panelHeight = (V_bottom - V_top) * ScreenResolution / PanelResolution(win)
        return max(200, panelHeight)
    endif
    return defaultHeight
End

Function GSE_TargetPanelWidth(leftCollapsed, rightCollapsed)
    Variable leftCollapsed
    Variable rightCollapsed

    if (leftCollapsed && rightCollapsed)
        return 160
    elseif (leftCollapsed)
        return 370
    elseif (rightCollapsed)
        return 826
    endif
    return 1170
End

Function GSE_GetLeftCollapsed()
    GSE_PreparePackage()
    NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
    return leftCollapsed
End

Function GSE_GetRightCollapsed()
    GSE_PreparePackage()
    NVAR rightCollapsed = root:Packages:GSE:GSE_RightCollapsed
    return rightCollapsed
End

Function GSE_ApplyFoldLayout()
    GSE_PreparePackage()
    NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
    NVAR rightCollapsed = root:Packages:GSE:GSE_RightCollapsed

    Variable graphX = leftCollapsed ? 8 : 826
    Variable graphY = leftCollapsed ? 42 : 8
    Variable graphHeight = leftCollapsed ? 548 : 582
    Variable graphListHeight = graphHeight - 90

    CheckBox ck_editExpand, win=GraphStyleEditor, value=!leftCollapsed
    CheckBox ck_graphExpand, win=GraphStyleEditor, value=!rightCollapsed

    if (!rightCollapsed)
        GroupBox gb_graphs, win=GraphStyleEditor, pos={graphX,graphY}, size={336,graphHeight}
        SetVariable sv_graphFilter, win=GraphStyleEditor, pos={graphX + 12,graphY + 18}
        CheckBox cb_graphAutoShow, win=GraphStyleEditor, pos={graphX + 12,graphY + 46}
        Button btn_graphShowAll, win=GraphStyleEditor, pos={graphX + 110,graphY + 42}
        Button btn_graphHideAll, win=GraphStyleEditor, pos={graphX + 206,graphY + 42}
        ListBox lb_graphs, win=GraphStyleEditor, pos={graphX + 12,graphY + 74}, size={312,graphListHeight}
    endif

    Variable editButtonX = leftCollapsed ? 8 : 704
    CheckBox ck_editExpand, win=GraphStyleEditor, pos={editButtonX,15}
    TitleBox tb_editExpand, win=GraphStyleEditor, pos={editButtonX + 18,12}
    CheckBox ck_graphExpand, win=GraphStyleEditor, pos={editButtonX + 58,15}
    TitleBox tb_graphExpand, win=GraphStyleEditor, pos={editButtonX + 76,12}
End

Function GSE_SetControlsHidden(controlList, hiddenMode)
    String controlList
    Variable hiddenMode

    DoWindow/F GraphStyleEditor
    ModifyControlList controlList disable=hiddenMode
End

Function/S GSE_TopGraphName()
    String graphList = WinList("*", ";", "WIN:1")
    if (ItemsInList(graphList) <= 0)
        return ""
    endif
    return StringFromList(0, graphList)
End

Function/S GSE_ReverseList(listStr)
    String listStr

    String reversed = ""
    Variable i, n = ItemsInList(listStr)
    for (i = n - 1; i >= 0; i -= 1)
        reversed += StringFromList(i, listStr) + ";"
    endfor
    return reversed
End

Function GSE_SetTargetGraph(winName_)
    String winName_
    String/G root:GSE_TargetGraphName = winName_
End

Function/S GSE_GetTargetGraph()
    SVAR/Z targetGraph = root:GSE_TargetGraphName
    if (!SVAR_Exists(targetGraph))
        return ""
    endif
    if (strlen(targetGraph) == 0)
        return ""
    endif

    DoWindow $targetGraph
    if (V_flag == 0)
        return ""
    endif
    return targetGraph
End

Function GSE_RefreshPanel()
    GSE_PreparePackage()
    NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed

    String winName_ = GSE_TopGraphName()
    if (strlen(winName_) == 0)
        DoAlert 0, "No active graph window. Activate a graph, then press Snap."
        return 1
    endif

    if (!leftCollapsed)
        GSE_AcquireGraphSettings(winName_, 1)
    else
        GSE_SetTargetGraph(winName_)
    endif
    GSE_UpdateGraphBrowserList(winName_)
    return 0
End

Function GSE_AcquireGraphSettings(winName_, saveSnapshot)
    String winName_
    Variable saveSnapshot

    GSE_ClearTraceHighlight()
    GSE_SetTargetGraph(winName_)
    SetVariable sv_graphName, win=GraphStyleEditor, value=_STR:winName_

    GSE_CreateTraceControls(winName_)
    GSE_LoadAxisSettings(winName_)
    if (saveSnapshot)
        GSE_SaveSnapshot(winName_)
    endif
    GSE_UpdateGraphBrowserList(winName_)
End

Function GSE_CreateTraceControls(winName_)
    String winName_

    GSE_PreparePackage()
    String traces = GSE_ReverseList(TraceNameList(winName_, ";", 1))
    Variable n = ItemsInList(traces)
    Variable i

    WAVE/T traceList = root:Packages:GSE:GSE_TraceList
    WAVE/T traceTitles = root:Packages:GSE:GSE_TraceTitles
    WAVE traceSel = root:Packages:GSE:GSE_TraceSel
    WAVE traceColors = root:Packages:GSE:GSE_TraceColors
    WAVE/T traceNames = root:Packages:GSE:GSE_TraceNames
    WAVE traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    WAVE traceMode = root:Packages:GSE:GSE_TraceMode
    WAVE traceR = root:Packages:GSE:GSE_TraceR
    WAVE traceG = root:Packages:GSE:GSE_TraceG
    WAVE traceB = root:Packages:GSE:GSE_TraceB
    WAVE traceMarker = root:Packages:GSE:GSE_TraceMarker
    WAVE traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    WAVE traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    WAVE traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    WAVE traceXScale = root:Packages:GSE:GSE_TraceXScale
    WAVE traceYScale = root:Packages:GSE:GSE_TraceYScale

    Redimension/N=(n,4) traceList
    Redimension/N=(n,4,3) traceSel
    Redimension/N=(n+2,3) traceColors
    Redimension/N=(n) traceNames
    Redimension/N=(n) traceVisible, traceApplyMode, traceMode, traceR, traceG, traceB
    Redimension/N=(n) traceMarker, traceMarkerSize, traceMarkerThick
    Redimension/N=(n) traceLineStyle
    Redimension/N=(n) traceXScale, traceYScale

    traceTitles[0] = ""
    traceTitles[1] = "Trace"
    traceTitles[2] = "Type"
    traceTitles[3] = "Color"
    traceSel = 0
    SetDimLabel 2, 1, backColors, traceSel
    SetDimLabel 2, 2, foreColors, traceSel
    traceColors = 65535
    GSE_SetTraceHiddenRowColor()

    for (i = 0; i < n; i += 1)
        String trace = StringFromList(i, traces)
        String infoStr = TraceInfo(winName_, trace, 0)
        WAVE/Z traceWave = TraceNameToWaveRef(winName_, trace)
        String traceLabel = trace
        if (WaveExists(traceWave))
            traceLabel = GetWavesDataFolder(traceWave, 2)
        endif

        String rgbStr = GSE_TraceRGBStringFromInfo(infoStr)
        Variable r = GSE_RGBComponent(rgbStr, 0)
        Variable g = GSE_RGBComponent(rgbStr, 1)
        Variable b = GSE_RGBComponent(rgbStr, 2)

        traceNames[i] = trace
        Variable rawMode = GSE_TraceModeFromInfo(infoStr, 0)
        traceVisible[i] = GSE_TraceVisibleFromInfo(infoStr)
        traceApplyMode[i] = GSE_ModeSupported(rawMode)
        traceMode[i] = rawMode
        traceR[i] = r
        traceG[i] = g
        traceB[i] = b
        traceMarker[i] = GSE_TraceNumberFromInfo(infoStr, "marker(x)", 19)
        traceMarkerSize[i] = GSE_TraceNumberFromInfo(infoStr, "msize(x)", 5)
        traceMarkerThick[i] = GSE_TraceThickFromInfo(infoStr, traceMode[i])
        traceLineStyle[i] = GSE_TraceNumberFromInfo(infoStr, "lstyle(x)", 0)
        traceXScale[i] = GSE_TracePairNumberFromInfo(infoStr, "muloffset(x)", 0, 1)
        traceYScale[i] = GSE_TracePairNumberFromInfo(infoStr, "muloffset(x)", 1, 1)
        if (traceXScale[i] == 0)
            traceXScale[i] = 1
        endif
        if (traceYScale[i] == 0)
            traceYScale[i] = 1
        endif
        traceList[i][0] = SelectString(traceVisible[i], "", "yes")
        traceList[i][1] = traceLabel
        traceList[i][2] = GSE_ModeDisplayString(traceMode[i])
        traceList[i][3] = ""
        GSE_SetTraceListColorCell(i)
    endfor

    ListBox lb_traces, win=GraphStyleEditor, listWave=traceList, selWave=traceSel, titleWave=traceTitles, colorWave=traceColors
    if (n > 0)
        Variable/G root:Packages:GSE:GSE_SelectedTraceRow = 0
        ListBox lb_traces, win=GraphStyleEditor, selRow=0
        GSE_UpdateSelectedTraceControls(0)
    else
        Variable/G root:Packages:GSE:GSE_SelectedTraceRow = -1
        GSE_UpdateSelectedTraceControls(-1)
    endif
End

Function GSE_ClearTraceControls()
    GSE_PreparePackage()
    WAVE/T traceList = root:Packages:GSE:GSE_TraceList
    WAVE traceSel = root:Packages:GSE:GSE_TraceSel
    WAVE traceColors = root:Packages:GSE:GSE_TraceColors
    Redimension/N=(0,4) traceList
    Redimension/N=(0,4,3) traceSel
    Redimension/N=(2,3) traceColors
    traceColors = 65535
    GSE_SetTraceHiddenRowColor()
End

Function GSE_PreparePackage()
    NewDataFolder/O root:Packages
    NewDataFolder/O root:Packages:GSE
    GSE_PrepareHighlightState()

    WAVE/T/Z traceList = root:Packages:GSE:GSE_TraceList
    if (!WaveExists(traceList))
        Make/O/T/N=(0,4) root:Packages:GSE:GSE_TraceList
    endif
    WAVE/Z traceSel = root:Packages:GSE:GSE_TraceSel
    if (!WaveExists(traceSel))
        Make/O/N=(0,4,3) root:Packages:GSE:GSE_TraceSel
    endif
    WAVE/Z traceColors = root:Packages:GSE:GSE_TraceColors
    if (!WaveExists(traceColors))
        Make/O/N=(1,3) root:Packages:GSE:GSE_TraceColors
    endif
    WAVE/T/Z traceTitles = root:Packages:GSE:GSE_TraceTitles
    if (!WaveExists(traceTitles))
        Make/O/T/N=4 root:Packages:GSE:GSE_TraceTitles
    endif
    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    if (!WaveExists(traceNames))
        Make/O/T/N=0 root:Packages:GSE:GSE_TraceNames
    endif
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    if (!WaveExists(traceVisible))
        Make/O/N=0 root:Packages:GSE:GSE_TraceShow
    endif
    WAVE/Z traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    if (!WaveExists(traceApplyMode))
        Make/O/N=0 root:Packages:GSE:GSE_TraceApplyMode
    endif
    WAVE/Z traceMode = root:Packages:GSE:GSE_TraceMode
    if (!WaveExists(traceMode))
        Make/O/N=0 root:Packages:GSE:GSE_TraceMode
    endif
    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    if (!WaveExists(traceR))
        Make/O/N=0 root:Packages:GSE:GSE_TraceR
    endif
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    if (!WaveExists(traceG))
        Make/O/N=0 root:Packages:GSE:GSE_TraceG
    endif
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    if (!WaveExists(traceB))
        Make/O/N=0 root:Packages:GSE:GSE_TraceB
    endif
    WAVE/Z traceMarker = root:Packages:GSE:GSE_TraceMarker
    if (!WaveExists(traceMarker))
        Make/O/N=0 root:Packages:GSE:GSE_TraceMarker
    endif
    WAVE/Z traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    if (!WaveExists(traceLineStyle))
        Make/O/N=0 root:Packages:GSE:GSE_TraceLineStyle
    endif
    WAVE/Z traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    if (!WaveExists(traceMarkerSize))
        Make/O/N=0 root:Packages:GSE:GSE_TraceMarkerSize
    endif
    WAVE/Z traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    if (!WaveExists(traceMarkerThick))
        Make/O/N=0 root:Packages:GSE:GSE_TraceMarkerThick
    endif
    WAVE/Z traceXScale = root:Packages:GSE:GSE_TraceXScale
    if (!WaveExists(traceXScale))
        Make/O/N=0 root:Packages:GSE:GSE_TraceXScale
    endif
    WAVE/Z traceYScale = root:Packages:GSE:GSE_TraceYScale
    if (!WaveExists(traceYScale))
        Make/O/N=0 root:Packages:GSE:GSE_TraceYScale
    endif
    WAVE/T/Z graphList = root:Packages:GSE:GSE_GraphList
    if (!WaveExists(graphList))
        Make/O/T/N=0 root:Packages:GSE:GSE_GraphList
    endif
    WAVE/Z graphSel = root:Packages:GSE:GSE_GraphSel
    if (!WaveExists(graphSel))
        Make/O/N=0 root:Packages:GSE:GSE_GraphSel
    endif
    SVAR/Z selectedGraph = root:Packages:GSE:GSE_BrowserSelectedGraph
    if (!SVAR_Exists(selectedGraph))
        String/G root:Packages:GSE:GSE_BrowserSelectedGraph = ""
    endif
    NVAR/Z prevHidden = root:Packages:GSE:GSE_BrowserPrevHidden
    if (!NVAR_Exists(prevHidden))
        Variable/G root:Packages:GSE:GSE_BrowserPrevHidden = 0
    endif
    SVAR/Z graphFilter = root:Packages:GSE:GSE_GraphFilter
    if (!SVAR_Exists(graphFilter))
        String/G root:Packages:GSE:GSE_GraphFilter = ""
    endif
    NVAR/Z leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
    if (!NVAR_Exists(leftCollapsed))
        Variable/G root:Packages:GSE:GSE_LeftCollapsed = 0
    endif
    NVAR/Z rightCollapsed = root:Packages:GSE:GSE_RightCollapsed
    if (!NVAR_Exists(rightCollapsed))
        Variable/G root:Packages:GSE:GSE_RightCollapsed = 0
    endif
End

Function GSE_UpdateGraphBrowserList(selectedGraph)
    String selectedGraph

    GSE_PreparePackage()
    WAVE/T graphList = root:Packages:GSE:GSE_GraphList
    WAVE graphSel = root:Packages:GSE:GSE_GraphSel
    SVAR graphFilter = root:Packages:GSE:GSE_GraphFilter

    String graphs = WinList("*", ";", "WIN:1")
    Variable total = ItemsInList(graphs)
    Variable nCols = 2
    Make/FREE/T/N=(total) sortedGraphs
    Variable i, n = 0
    for (i = 0; i < total; i += 1)
        String graphName = StringFromList(i, graphs)
        if (GSE_GraphMatchesFilter(graphName, graphFilter))
            sortedGraphs[n] = graphName
            n += 1
        endif
    endfor
    Redimension/N=(n) sortedGraphs
    Sort/A sortedGraphs, sortedGraphs

    Variable nRows = max(1, ceil(n / nCols))
    Redimension/N=(nRows,nCols) graphList
    Redimension/N=(nRows,nCols) graphSel
    graphList = ""
    graphSel = 0

    Variable row, col
    for (i = 0; i < n; i += 1)
        row = floor(i / nCols)
        col = mod(i, nCols)
        graphList[row][col] = sortedGraphs[i]
        if (CmpStr(graphList[row][col], selectedGraph) == 0)
            graphSel[row][col] = 1
        endif
    endfor

    DoWindow GraphStyleEditor
    NVAR rightCollapsed = root:Packages:GSE:GSE_RightCollapsed
    if (V_flag && !rightCollapsed)
        ListBox lb_graphs, win=GraphStyleEditor, listWave=graphList, selWave=graphSel
    endif
End

Function GSE_GraphFilterSetVar(sva) : SetVariableControl
    STRUCT WMSetVariableAction &sva

    if ((sva.eventCode == 1) || (sva.eventCode == 2))
        GSE_PreparePackage()
        SVAR graphFilter = root:Packages:GSE:GSE_GraphFilter
        graphFilter = sva.sval
        GSE_UpdateGraphBrowserList(GSE_GetTargetGraph())
    endif
    return 0
End

Function GSE_GraphMatchesFilter(graphName, filterText)
    String graphName, filterText

    String filter = GSE_Trim(filterText)
    if (strlen(filter) == 0)
        return 1
    endif

    if (StringMatch(graphName, "*" + filter + "*"))
        return 1
    endif

    String traces = TraceNameList(graphName, ";", 1)
    Variable i, n = ItemsInList(traces)
    for (i = 0; i < n; i += 1)
        String trace = StringFromList(i, traces)
        if (StringMatch(trace, "*" + filter + "*"))
            return 1
        endif

        WAVE/Z traceWave = TraceNameToWaveRef(graphName, trace)
        if (WaveExists(traceWave))
            String wavePath = GetWavesDataFolder(traceWave, 2)
            if (StringMatch(wavePath, "*" + filter + "*"))
                return 1
            endif
        endif
    endfor
    return 0
End

Function/S GSE_Trim(s)
    String s

    String out = s
    do
        if (strlen(out) == 0)
            return out
        endif
        if (CmpStr(out[0], " ") != 0 && char2num(out[0]) != 9)
            break
        endif
        out = out[1, inf]
    while (1)

    do
        if (strlen(out) == 0)
            return out
        endif
        if (CmpStr(out[strlen(out) - 1], " ") != 0 && char2num(out[strlen(out) - 1]) != 9)
            break
        endif
        out = out[0, strlen(out) - 2]
    while (1)
    return out
End

Function GSE_GraphListBoxProc(lba) : ListBoxControl
    STRUCT WMListboxAction &lba

    if ((lba.eventCode == 4) || (lba.eventCode == 5))
        if (lba.row < 0 || lba.col < 0)
            return 0
        endif

        WAVE/T/Z graphList = root:Packages:GSE:GSE_GraphList
        if (!WaveExists(graphList) || lba.row >= DimSize(graphList, 0) || lba.col >= DimSize(graphList, 1))
            return 0
        endif

        String graphName = graphList[lba.row][lba.col]
        GSE_SelectGraphFromBrowser(graphName)
    endif
    return 0
End

Function GSE_SelectGraphFromBrowser(graphName)
    String graphName

    if (strlen(graphName) == 0)
        return 0
    endif

    GSE_PreparePackage()
    SVAR selectedGraph = root:Packages:GSE:GSE_BrowserSelectedGraph
    NVAR prevHidden = root:Packages:GSE:GSE_BrowserPrevHidden

    ControlInfo/W=GraphStyleEditor cb_graphAutoShow
    Variable autoShow = V_Value

    if (autoShow && strlen(selectedGraph) > 0 && CmpStr(selectedGraph, graphName) != 0)
        DoWindow $selectedGraph
        if (V_flag)
            DoWindow/HIDE=(prevHidden) $selectedGraph
        endif
    endif

    DoWindow/HIDE=? $graphName
    prevHidden = (V_flag == 2)
    if (V_flag == 0)
        return 0
    endif

    if (autoShow)
        DoWindow/HIDE=0 $graphName
    endif
    DoWindow/F $graphName
    selectedGraph = graphName
    NVAR leftCollapsed = root:Packages:GSE:GSE_LeftCollapsed
    if (!leftCollapsed)
        GSE_AcquireGraphSettings(graphName, 1)
    else
        GSE_SetTargetGraph(graphName)
        GSE_UpdateGraphBrowserList(graphName)
    endif
End

Function GSE_GraphShowAllButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_ShowHideBrowserGraphs(0)
    return 0
End

Function GSE_GraphHideAllButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_ShowHideBrowserGraphs(1)
    return 0
End

Function GSE_ShowHideBrowserGraphs(hideGraphs)
    Variable hideGraphs

    WAVE/T/Z graphList = root:Packages:GSE:GSE_GraphList
    if (!WaveExists(graphList))
        return 0
    endif

    Variable row, col
    for (row = 0; row < DimSize(graphList, 0); row += 1)
        for (col = 0; col < DimSize(graphList, 1); col += 1)
            if (strlen(graphList[row][col]) > 0)
                DoWindow/HIDE=(hideGraphs) $graphList[row][col]
            endif
        endfor
    endfor
    GSE_UpdateGraphBrowserList(GSE_GetTargetGraph())
End

Function GSE_PrepareHighlightState()
    NewDataFolder/O root:Packages
    NewDataFolder/O root:Packages:GSE

    SVAR/Z highlightGraph = root:Packages:GSE:GSE_HighlightGraph
    if (!SVAR_Exists(highlightGraph))
        String/G root:Packages:GSE:GSE_HighlightGraph = ""
    endif
    SVAR/Z highlightTrace = root:Packages:GSE:GSE_HighlightTrace
    if (!SVAR_Exists(highlightTrace))
        String/G root:Packages:GSE:GSE_HighlightTrace = ""
    endif
    NVAR/Z highlightActive = root:Packages:GSE:GSE_HighlightActive
    if (!NVAR_Exists(highlightActive))
        Variable/G root:Packages:GSE:GSE_HighlightActive = 0
    endif
    NVAR/Z highlightLineSize = root:Packages:GSE:GSE_HighlightLineSize
    if (!NVAR_Exists(highlightLineSize))
        Variable/G root:Packages:GSE:GSE_HighlightLineSize = 1
    endif
    NVAR/Z highlightMarkerSize = root:Packages:GSE:GSE_HighlightMarkerSize
    if (!NVAR_Exists(highlightMarkerSize))
        Variable/G root:Packages:GSE:GSE_HighlightMarkerSize = 5
    endif
    NVAR/Z highlightMarkerThick = root:Packages:GSE:GSE_HighlightMarkerThick
    if (!NVAR_Exists(highlightMarkerThick))
        Variable/G root:Packages:GSE:GSE_HighlightMarkerThick = 1
    endif
    NVAR/Z highlightBoldLineSize = root:Packages:GSE:GSE_HighlightBoldLineSize
    if (!NVAR_Exists(highlightBoldLineSize))
        Variable/G root:Packages:GSE:GSE_HighlightBoldLineSize = 2.5
    endif
    NVAR/Z highlightBoldMarkerSize = root:Packages:GSE:GSE_HighlightBoldMarkerSize
    if (!NVAR_Exists(highlightBoldMarkerSize))
        Variable/G root:Packages:GSE:GSE_HighlightBoldMarkerSize = 7
    endif
    NVAR/Z highlightBoldMarkerThick = root:Packages:GSE:GSE_HighlightBoldMarkerThick
    if (!NVAR_Exists(highlightBoldMarkerThick))
        Variable/G root:Packages:GSE:GSE_HighlightBoldMarkerThick = 2
    endif
    NVAR/Z highlightBlinkOn = root:Packages:GSE:GSE_HighlightBlinkOn
    if (!NVAR_Exists(highlightBlinkOn))
        Variable/G root:Packages:GSE:GSE_HighlightBlinkOn = 0
    endif
End

Function GSE_TraceListBoxProc(lba) : ListBoxControl
    STRUCT WMListboxAction &lba

    if ((lba.eventCode == 4) || (lba.eventCode == 5))
        Variable/G root:Packages:GSE:GSE_SelectedTraceRow = lba.row
        GSE_UpdateSelectedTraceControls(lba.row)
    endif
    return 0
End

Function GSE_UpdateSelectedTraceControls(rowIndex)
    Variable rowIndex

    WAVE/T/Z traceList = root:Packages:GSE:GSE_TraceList
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE/Z traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    WAVE/Z traceMode = root:Packages:GSE:GSE_TraceMode
    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    WAVE/Z traceMarker = root:Packages:GSE:GSE_TraceMarker
    WAVE/Z traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    WAVE/Z traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    WAVE/Z traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    WAVE/Z traceXScale = root:Packages:GSE:GSE_TraceXScale
    WAVE/Z traceYScale = root:Packages:GSE:GSE_TraceYScale

    if (!WaveExists(traceList) || rowIndex < 0 || rowIndex >= DimSize(traceList, 0))
        GSE_ClearTraceHighlight()
        CheckBox cb_traceVisible, win=GraphStyleEditor, value=0, disable=2
        CheckBox cb_applyType, win=GraphStyleEditor, value=0, disable=2
        PopupMenu pm_selectedMode, win=GraphStyleEditor, mode=1, disable=2
        PopupMenu pm_selectedColor, win=GraphStyleEditor, popColor=(0,0,0), disable=2
        PopupMenu pm_selectedMarker, win=GraphStyleEditor, mode=1, disable=2
        PopupMenu pm_selectedLineStyle, win=GraphStyleEditor, mode=1, disable=2
        SetVariable sv_markerSize, win=GraphStyleEditor, value=_NUM:5, disable=2
        SetVariable sv_markerThick, win=GraphStyleEditor, value=_NUM:1, disable=2
        SetVariable sv_traceXScale, win=GraphStyleEditor, value=_NUM:1, disable=2
        SetVariable sv_traceYScale, win=GraphStyleEditor, value=_NUM:1, disable=2
        return 0
    endif

    CheckBox cb_traceVisible, win=GraphStyleEditor, value=traceVisible[rowIndex], disable=0
    CheckBox cb_applyType, win=GraphStyleEditor, value=traceApplyMode[rowIndex], disable=0
    PopupMenu pm_selectedMode, win=GraphStyleEditor, mode=GSE_ModePopupIndexFromValue(traceMode[rowIndex]), disable=(traceApplyMode[rowIndex] ? 0 : 2)
    PopupMenu pm_selectedColor, win=GraphStyleEditor, popColor=(traceR[rowIndex],traceG[rowIndex],traceB[rowIndex]), disable=0
    PopupMenu pm_selectedMarker, win=GraphStyleEditor, mode=GSE_MarkerPopupIndex(traceMarker[rowIndex]), disable=GSE_MarkerControlsDisabled(traceMode[rowIndex])
    PopupMenu pm_selectedLineStyle, win=GraphStyleEditor, mode=GSE_LineStylePopupIndex(traceLineStyle[rowIndex]), disable=GSE_LineStyleControlsDisabled(traceMode[rowIndex])
    SetVariable sv_markerSize, win=GraphStyleEditor, value=_NUM:traceMarkerSize[rowIndex], disable=GSE_MarkerControlsDisabled(traceMode[rowIndex])
    SetVariable sv_markerThick, win=GraphStyleEditor, value=_NUM:traceMarkerThick[rowIndex], disable=GSE_ThickControlDisabled(traceMode[rowIndex])
    SetVariable sv_traceXScale, win=GraphStyleEditor, value=_NUM:traceXScale[rowIndex], disable=0
    SetVariable sv_traceYScale, win=GraphStyleEditor, value=_NUM:traceYScale[rowIndex], disable=0
    GSE_HighlightTraceRow(rowIndex)
End

Function GSE_RowSelectedForEdit(rowIndex, activeRow)
    Variable rowIndex, activeRow

    WAVE/Z traceSel = root:Packages:GSE:GSE_TraceSel
    if (WaveExists(traceSel) && rowIndex >= 0 && rowIndex < DimSize(traceSel, 0))
        Variable col, nCols = DimSize(traceSel, 1)
        for (col = 0; col < nCols; col += 1)
            if (traceSel[rowIndex][col][0] != 0)
                return 1
            endif
        endfor
    endif
    return (rowIndex == activeRow)
End

Function GSE_HighlightTraceRow(rowIndex)
    Variable rowIndex

    String winName_ = GSE_GetTargetGraph()
    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    if ((strlen(winName_) == 0) || !WaveExists(traceNames) || rowIndex < 0 || rowIndex >= numpnts(traceNames))
        GSE_ClearTraceHighlight()
        return 1
    endif

    String trace = traceNames[rowIndex]
    String currentTraces = TraceNameList(winName_, ";", 1)
    if (WhichListItem(trace, currentTraces) < 0)
        GSE_ClearTraceHighlight()
        return 1
    endif

    if (WaveExists(traceVisible) && traceVisible[rowIndex] == 0)
        GSE_ClearTraceHighlight()
        return 0
    endif

    GSE_ClearTraceHighlight()
    GSE_PrepareHighlightState()

    String info = TraceInfo(winName_, trace, 0)
    Variable lineSize = GSE_TraceNumberFromInfo(info, "lsize(x)", 1)
    Variable markerSize = GSE_TraceNumberFromInfo(info, "msize(x)", 5)
    Variable markerThick = GSE_TraceNumberFromInfo(info, "mrkThick(x)", 1)

    SVAR highlightGraph = root:Packages:GSE:GSE_HighlightGraph
    SVAR highlightTrace = root:Packages:GSE:GSE_HighlightTrace
    NVAR highlightActive = root:Packages:GSE:GSE_HighlightActive
    NVAR highlightLineSize = root:Packages:GSE:GSE_HighlightLineSize
    NVAR highlightMarkerSize = root:Packages:GSE:GSE_HighlightMarkerSize
    NVAR highlightMarkerThick = root:Packages:GSE:GSE_HighlightMarkerThick
    NVAR highlightBoldLineSize = root:Packages:GSE:GSE_HighlightBoldLineSize
    NVAR highlightBoldMarkerSize = root:Packages:GSE:GSE_HighlightBoldMarkerSize
    NVAR highlightBoldMarkerThick = root:Packages:GSE:GSE_HighlightBoldMarkerThick
    NVAR highlightBlinkOn = root:Packages:GSE:GSE_HighlightBlinkOn

    highlightGraph = winName_
    highlightTrace = trace
    highlightLineSize = lineSize
    highlightMarkerSize = markerSize
    highlightMarkerThick = markerThick

    Variable boldLineSize = lineSize * 2
    if (boldLineSize < lineSize + 1.5)
        boldLineSize = lineSize + 1.5
    endif
    if (boldLineSize < 2.5)
        boldLineSize = 2.5
    endif

    Variable boldMarkerSize = markerSize + 2
    if (boldMarkerSize < markerSize * 1.45)
        boldMarkerSize = markerSize * 1.45
    endif

    Variable boldMarkerThick = markerThick + 1.5
    if (boldMarkerThick < 2)
        boldMarkerThick = 2
    endif

    highlightBoldLineSize = boldLineSize
    highlightBoldMarkerSize = boldMarkerSize
    highlightBoldMarkerThick = boldMarkerThick
    highlightBlinkOn = 0
    highlightActive = 1

    GSE_ApplyTraceBlinkState(1)
    return 0
End

Function GSE_ClearTraceHighlight()
    GSE_PrepareHighlightState()
    GSE_StopTraceBlinkTask()

    SVAR highlightGraph = root:Packages:GSE:GSE_HighlightGraph
    SVAR highlightTrace = root:Packages:GSE:GSE_HighlightTrace
    NVAR highlightActive = root:Packages:GSE:GSE_HighlightActive
    NVAR highlightLineSize = root:Packages:GSE:GSE_HighlightLineSize
    NVAR highlightMarkerSize = root:Packages:GSE:GSE_HighlightMarkerSize
    NVAR highlightMarkerThick = root:Packages:GSE:GSE_HighlightMarkerThick
    NVAR highlightBlinkOn = root:Packages:GSE:GSE_HighlightBlinkOn

    if (highlightActive == 0)
        return 0
    endif

    if ((strlen(highlightGraph) > 0) && (strlen(highlightTrace) > 0))
        DoWindow $highlightGraph
        if (V_flag != 0)
            String currentTraces = TraceNameList(highlightGraph, ";", 1)
            if (WhichListItem(highlightTrace, currentTraces) >= 0)
                GSE_SetTraceHighlightStyle(highlightGraph, highlightTrace, highlightLineSize, highlightMarkerSize, highlightMarkerThick)
            endif
        endif
    endif

    highlightGraph = ""
    highlightTrace = ""
    highlightActive = 0
    highlightBlinkOn = 0
    return 0
End

Function GSE_StartTraceBlinkTask()
    CtrlNamedBackground GSETraceBlink status
    Variable run = NumberByKey("RUN", S_info, ":", ";")
    if ((numtype(run) != 0) || (run == 0))
        CtrlNamedBackground GSETraceBlink, burst=0, dialogsOK=1, period=30, proc=GSE_TraceBlinkBackground, start
    endif
End

Function GSE_StopTraceBlinkTask()
    CtrlNamedBackground GSETraceBlink status
    Variable run = NumberByKey("RUN", S_info, ":", ";")
    if ((numtype(run) == 0) && (run == 1))
        CtrlNamedBackground GSETraceBlink, stop=1
    endif
End

Function GSE_TraceBlinkBackground(s)
    STRUCT WMBackgroundStruct &s

    GSE_PrepareHighlightState()
    NVAR highlightActive = root:Packages:GSE:GSE_HighlightActive
    if (highlightActive == 0)
        GSE_StopTraceBlinkTask()
        return 1
    endif

    DoWindow GraphStyleEditor
    if (V_flag == 0)
        GSE_ClearTraceHighlight()
        return 1
    endif

    SVAR highlightGraph = root:Packages:GSE:GSE_HighlightGraph
    SVAR highlightTrace = root:Packages:GSE:GSE_HighlightTrace
    if ((strlen(highlightGraph) == 0) || (strlen(highlightTrace) == 0))
        GSE_ClearTraceHighlight()
        return 1
    endif

    DoWindow $highlightGraph
    if (V_flag == 0)
        GSE_ClearTraceHighlight()
        return 1
    endif

    String currentTraces = TraceNameList(highlightGraph, ";", 1)
    if (WhichListItem(highlightTrace, currentTraces) < 0)
        GSE_ClearTraceHighlight()
        return 1
    endif

    NVAR highlightBlinkOn = root:Packages:GSE:GSE_HighlightBlinkOn
    GSE_ApplyTraceBlinkState(!highlightBlinkOn)
    return 0
End

Function GSE_ApplyTraceBlinkState(turnOn)
    Variable turnOn

    GSE_PrepareHighlightState()
    SVAR highlightGraph = root:Packages:GSE:GSE_HighlightGraph
    SVAR highlightTrace = root:Packages:GSE:GSE_HighlightTrace
    NVAR highlightLineSize = root:Packages:GSE:GSE_HighlightLineSize
    NVAR highlightMarkerSize = root:Packages:GSE:GSE_HighlightMarkerSize
    NVAR highlightMarkerThick = root:Packages:GSE:GSE_HighlightMarkerThick
    NVAR highlightBoldLineSize = root:Packages:GSE:GSE_HighlightBoldLineSize
    NVAR highlightBoldMarkerSize = root:Packages:GSE:GSE_HighlightBoldMarkerSize
    NVAR highlightBoldMarkerThick = root:Packages:GSE:GSE_HighlightBoldMarkerThick
    NVAR highlightBlinkOn = root:Packages:GSE:GSE_HighlightBlinkOn

    if ((strlen(highlightGraph) == 0) || (strlen(highlightTrace) == 0))
        return 1
    endif

    if (turnOn)
        GSE_SetTraceHighlightStyle(highlightGraph, highlightTrace, highlightBoldLineSize, highlightBoldMarkerSize, highlightBoldMarkerThick)
        highlightBlinkOn = 1
    else
        GSE_SetTraceHighlightStyle(highlightGraph, highlightTrace, highlightLineSize, highlightMarkerSize, highlightMarkerThick)
        highlightBlinkOn = 0
    endif
    return 0
End

Function GSE_SetTraceHighlightStyle(winName_, trace, lineSize, markerSize, markerThick)
    String winName_, trace
    Variable lineSize, markerSize, markerThick

    ModifyGraph/W=$winName_ lsize($trace)=lineSize
    ModifyGraph/W=$winName_ msize($trace)=markerSize
    ModifyGraph/W=$winName_ mrkThick($trace)=markerThick
End

Function GSE_SelectedTraceRow()
    NVAR/Z rowIndex = root:Packages:GSE:GSE_SelectedTraceRow
    if (!NVAR_Exists(rowIndex))
        return -1
    endif
    return rowIndex
End

Function GSE_SelectedVisibleCheck(ctrlName, checked) : CheckBoxControl
    String ctrlName
    Variable checked

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    if (WaveExists(traceVisible) && rowIndex >= 0)
        Variable i, n = numpnts(traceVisible)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceVisible[i] = checked
                GSE_UpdateTraceListRow(i)
            endif
        endfor
        GSE_HighlightTraceRow(rowIndex)
    endif
    return 0
End

Function GSE_ApplyTypeCheck(ctrlName, checked) : CheckBoxControl
    String ctrlName
    Variable checked

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    if (WaveExists(traceApplyMode) && rowIndex >= 0)
        Variable i, n = numpnts(traceApplyMode)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceApplyMode[i] = checked
            endif
        endfor
        GSE_UpdateSelectedTraceControls(rowIndex)
    endif
    return 0
End

Function GSE_SelectedModePopup(ctrlName, popNum, popStr) : PopupMenuControl
    String ctrlName
    Variable popNum
    String popStr

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceMode = root:Packages:GSE:GSE_TraceMode
    if (WaveExists(traceMode) && rowIndex >= 0)
        Variable i, n = numpnts(traceMode)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceMode[i] = GSE_ModeValue(popStr)
                GSE_UpdateTraceListRow(i)
            endif
        endfor
        GSE_UpdateSelectedTraceControls(rowIndex)
    endif
    return 0
End

Function GSE_SelectedMarkerPopup(ctrlName, popNum, popStr) : PopupMenuControl
    String ctrlName
    Variable popNum
    String popStr

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceMarker = root:Packages:GSE:GSE_TraceMarker
    if (WaveExists(traceMarker) && rowIndex >= 0)
        Variable i, n = numpnts(traceMarker)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceMarker[i] = popNum - 1
            endif
        endfor
    endif
    return 0
End

Function GSE_SelectedLineStylePopup(ctrlName, popNum, popStr) : PopupMenuControl
    String ctrlName
    Variable popNum
    String popStr

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    if (WaveExists(traceLineStyle) && rowIndex >= 0)
        Variable i, n = numpnts(traceLineStyle)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceLineStyle[i] = popNum - 1
            endif
        endfor
    endif
    return 0
End

Function GSE_SelectedMarkerSize(ctrlName, varNum, varStr, varName) : SetVariableControl
    String ctrlName, varStr, varName
    Variable varNum

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    if (WaveExists(traceMarkerSize) && rowIndex >= 0)
        Variable i, n = numpnts(traceMarkerSize)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceMarkerSize[i] = varNum
            endif
        endfor
    endif
    return 0
End

Function GSE_SelectedMarkerThick(ctrlName, varNum, varStr, varName) : SetVariableControl
    String ctrlName, varStr, varName
    Variable varNum

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    if (WaveExists(traceMarkerThick) && rowIndex >= 0)
        Variable i, n = numpnts(traceMarkerThick)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                traceMarkerThick[i] = varNum
            endif
        endfor
    endif
    return 0
End

Function GSE_SelectedTraceXScale(ctrlName, varNum, varStr, varName) : SetVariableControl
    String ctrlName, varStr, varName
    Variable varNum
    if (varNum == 0)
        varNum = 1
        SetVariable sv_traceXScale, win=GraphStyleEditor, value=_NUM:1
    endif
    return GSE_SetSelectedTraceNumericWave("root:Packages:GSE:GSE_TraceXScale", varNum)
End

Function GSE_SelectedTraceYScale(ctrlName, varNum, varStr, varName) : SetVariableControl
    String ctrlName, varStr, varName
    Variable varNum
    if (varNum == 0)
        varNum = 1
        SetVariable sv_traceYScale, win=GraphStyleEditor, value=_NUM:1
    endif
    return GSE_SetSelectedTraceNumericWave("root:Packages:GSE:GSE_TraceYScale", varNum)
End

Function GSE_SetSelectedTraceNumericWave(wavePath, value)
    String wavePath
    Variable value

    Variable rowIndex = GSE_SelectedTraceRow()
    WAVE/Z targetWave = $wavePath
    if (!WaveExists(targetWave) || rowIndex < 0)
        return 1
    endif

    Variable i, n = numpnts(targetWave)
    for (i = 0; i < n; i += 1)
        if (GSE_RowSelectedForEdit(i, rowIndex))
            targetWave[i] = value
        endif
    endfor
    return 0
End

Function GSE_SelectedColorPopup(ctrlName, popNum, popStr) : PopupMenuControl
    String ctrlName
    Variable popNum
    String popStr

    Variable rowIndex = GSE_SelectedTraceRow()
    if (rowIndex < 0)
        return 1
    endif

    ControlInfo/W=GraphStyleEditor pm_selectedColor
    String colorText = S_Value
    if (strlen(colorText) == 0)
        colorText = popStr
    endif
    Variable r = GSE_RGBComponent(colorText, 0)
    Variable g = GSE_RGBComponent(colorText, 1)
    Variable b = GSE_RGBComponent(colorText, 2)
    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    if (WaveExists(traceR))
        Variable i, n = numpnts(traceR)
        for (i = 0; i < n; i += 1)
            if (GSE_RowSelectedForEdit(i, rowIndex))
                GSE_SetTraceColorControls(i, r, g, b)
            endif
        endfor
    endif
    return 0
End

Function GSE_TraceUpButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_MoveSelectedTrace(-1)
    return 0
End

Function GSE_TraceDownButton(ctrlName) : ButtonControl
    String ctrlName
    GSE_MoveSelectedTrace(1)
    return 0
End

Function GSE_ThinTraceButton(ctrlName) : ButtonControl
    String ctrlName

    Variable rowIndex = GSE_SelectedTraceRow()
    if (rowIndex < 0)
        DoAlert 0, "Select a trace first."
        return 1
    endif

    Variable step = round(GSE_NumericControlValueDefault("sv_thinStep", 10))
    if (step < 2)
        DoAlert 0, "Thin step must be 2 or larger."
        return 1
    endif

    String winName_ = GSE_GetTargetGraph()
    if (strlen(winName_) == 0)
        DoAlert 0, "No target graph."
        return 1
    endif

    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    if (!WaveExists(traceNames) || rowIndex >= numpnts(traceNames))
        DoAlert 0, "Selected trace is not available."
        return 1
    endif

    String trace = traceNames[rowIndex]
    GSE_ClearTraceHighlight()
    GSE_ThinTrace(winName_, trace, step)
    GSE_AcquireGraphSettings(winName_, 0)
    DoWindow/F GraphStyleEditor
    return 0
End

Function GSE_MoveSelectedTrace(direction)
    Variable direction

    Variable rowIndex = GSE_SelectedTraceRow()
    Variable otherRow = rowIndex + direction
    WAVE/T/Z traceList = root:Packages:GSE:GSE_TraceList
    if (!WaveExists(traceList) || rowIndex < 0 || otherRow < 0 || rowIndex >= DimSize(traceList, 0) || otherRow >= DimSize(traceList, 0))
        return 1
    endif

    String winName_ = GSE_GetTargetGraph()
    if (strlen(winName_) == 0)
        DoAlert 0, "No target graph."
        return 1
    endif

    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    if (!WaveExists(traceNames) || rowIndex >= numpnts(traceNames) || otherRow >= numpnts(traceNames))
        return 1
    endif
    String selectedTrace = traceNames[rowIndex]
    String otherTrace = traceNames[otherRow]

    GSE_ClearTraceHighlight()
    GSE_ReorderAdjacentTraces(winName_, selectedTrace, otherTrace, direction)
    GSE_SwapTraceRows(rowIndex, otherRow)
    Variable/G root:Packages:GSE:GSE_SelectedTraceRow = otherRow
    ListBox lb_traces, win=GraphStyleEditor, selRow=otherRow
    GSE_UpdateSelectedTraceControls(otherRow)
    DoWindow/F GraphStyleEditor
    return 0
End

Function GSE_ReorderAdjacentTraces(winName_, selectedTrace, otherTrace, direction)
    String winName_, selectedTrace, otherTrace
    Variable direction

    String currentTraces = TraceNameList(winName_, ";", 1)
    if ((WhichListItem(selectedTrace, currentTraces) < 0) || (WhichListItem(otherTrace, currentTraces) < 0))
        return 1
    endif

    if (direction < 0)
        ReorderTraces/W=$winName_ $selectedTrace, {$otherTrace}
    else
        ReorderTraces/W=$winName_ $otherTrace, {$selectedTrace}
    endif
    return 0
End

Function GSE_SwapTraceRows(rowA, rowB)
    Variable rowA, rowB

    WAVE/T traceList = root:Packages:GSE:GSE_TraceList
    WAVE/T traceNames = root:Packages:GSE:GSE_TraceNames
    WAVE traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    WAVE traceMode = root:Packages:GSE:GSE_TraceMode
    WAVE traceR = root:Packages:GSE:GSE_TraceR
    WAVE traceG = root:Packages:GSE:GSE_TraceG
    WAVE traceB = root:Packages:GSE:GSE_TraceB
    WAVE traceMarker = root:Packages:GSE:GSE_TraceMarker
    WAVE traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    WAVE traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    WAVE traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    WAVE traceXScale = root:Packages:GSE:GSE_TraceXScale
    WAVE traceYScale = root:Packages:GSE:GSE_TraceYScale

    Variable col
    for (col = 0; col < DimSize(traceList, 1); col += 1)
        String tempText = traceList[rowA][col]
        traceList[rowA][col] = traceList[rowB][col]
        traceList[rowB][col] = tempText
    endfor

    String tempName = traceNames[rowA]
    traceNames[rowA] = traceNames[rowB]
    traceNames[rowB] = tempName
    GSE_SwapNumericWaveValues(traceVisible, rowA, rowB)
    GSE_SwapNumericWaveValues(traceApplyMode, rowA, rowB)
    GSE_SwapNumericWaveValues(traceMode, rowA, rowB)
    GSE_SwapNumericWaveValues(traceR, rowA, rowB)
    GSE_SwapNumericWaveValues(traceG, rowA, rowB)
    GSE_SwapNumericWaveValues(traceB, rowA, rowB)
    GSE_SwapNumericWaveValues(traceMarker, rowA, rowB)
    GSE_SwapNumericWaveValues(traceLineStyle, rowA, rowB)
    GSE_SwapNumericWaveValues(traceMarkerSize, rowA, rowB)
    GSE_SwapNumericWaveValues(traceMarkerThick, rowA, rowB)
    GSE_SwapNumericWaveValues(traceXScale, rowA, rowB)
    GSE_SwapNumericWaveValues(traceYScale, rowA, rowB)
    GSE_SetTraceListColorCell(rowA)
    GSE_SetTraceListColorCell(rowB)
End

Function GSE_SwapNumericWaveValues(w, rowA, rowB)
    WAVE w
    Variable rowA, rowB

    Variable tempValue = w[rowA]
    w[rowA] = w[rowB]
    w[rowB] = tempValue
End

Function GSE_UpdateTraceListRow(rowIndex)
    Variable rowIndex

    WAVE/T traceList = root:Packages:GSE:GSE_TraceList
    WAVE traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE traceMode = root:Packages:GSE:GSE_TraceMode
    if (rowIndex < 0 || rowIndex >= DimSize(traceList, 0))
        return 1
    endif

    traceList[rowIndex][0] = SelectString(traceVisible[rowIndex], "", "yes")
    traceList[rowIndex][2] = GSE_ModeDisplayString(traceMode[rowIndex])
    traceList[rowIndex][3] = ""
    GSE_SetTraceListColorCell(rowIndex)
End

Function GSE_SetTraceListColorCell(rowIndex)
    Variable rowIndex

    WAVE/Z traceSel = root:Packages:GSE:GSE_TraceSel
    WAVE/Z traceColors = root:Packages:GSE:GSE_TraceColors
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    if (!WaveExists(traceSel) || !WaveExists(traceColors) || !WaveExists(traceVisible) || !WaveExists(traceR) || !WaveExists(traceG) || !WaveExists(traceB))
        return 1
    endif
    if (rowIndex < 0 || rowIndex >= DimSize(traceSel, 0))
        return 1
    endif

    GSE_SetTraceHiddenRowColor()

    Variable col, nCols = DimSize(traceSel, 1)
    if (traceVisible[rowIndex] == 0)
        for (col = 0; col < nCols; col += 1)
            traceSel[rowIndex][col][%backColors] = 1
            traceSel[rowIndex][col][%foreColors] = 0
        endfor
        return 0
    endif

    Variable colorIndex = rowIndex + 2
    if (colorIndex >= DimSize(traceColors, 0))
        Redimension/N=(colorIndex + 1,3) traceColors
        GSE_SetTraceHiddenRowColor()
    endif

    for (col = 0; col < nCols; col += 1)
        traceSel[rowIndex][col][%backColors] = 0
        traceSel[rowIndex][col][%foreColors] = 0
    endfor

    traceColors[colorIndex][0] = traceR[rowIndex]
    traceColors[colorIndex][1] = traceG[rowIndex]
    traceColors[colorIndex][2] = traceB[rowIndex]
    traceSel[rowIndex][3][%backColors] = colorIndex
    traceSel[rowIndex][3][%foreColors] = 0
    return 0
End

Function GSE_SetTraceHiddenRowColor()
    WAVE/Z traceColors = root:Packages:GSE:GSE_TraceColors
    if (!WaveExists(traceColors))
        return 1
    endif
    if (DimSize(traceColors, 0) < 2)
        Redimension/N=(2,3) traceColors
    endif

    traceColors[0][0] = 65535
    traceColors[0][1] = 65535
    traceColors[0][2] = 65535
    traceColors[1][0] = 56540
    traceColors[1][1] = 56540
    traceColors[1][2] = 56540
    return 0
End

Function GSE_LoadAxisSettings(winName_)
    String winName_
    String bottomInfo = AxisInfo(winName_, "bottom")
    String leftInfo = AxisInfo(winName_, "left")

    String bottomLabel = GSE_AxisLabelFromRecreation(winName_, "bottom")
    String leftLabel = GSE_AxisLabelFromRecreation(winName_, "left")
    if (strlen(bottomLabel) == 0)
        bottomLabel = GSE_AxisString(bottomInfo, "bottom", "label", "")
    endif
    if (strlen(leftLabel) == 0)
        leftLabel = GSE_AxisString(leftInfo, "left", "label", "")
    endif

    Variable currentFontSize = GSE_AxisNumber(bottomInfo, "bottom", "fSize", GSE_AxisNumber(leftInfo, "left", "fSize", 16))
    SetVariable sv_labelFontSize, win=GraphStyleEditor, value=_NUM:GSE_LabelFontSize(bottomLabel, GSE_LabelFontSize(leftLabel, currentFontSize))
    Variable bottomLabelOn = 1
    Variable leftLabelOn = 1
    if (strlen(bottomLabel) > 0)
        bottomLabel = GSE_LabelToFriendlyMarkup(bottomLabel)
        GSE_SetStoredAxisLabel("bottom", bottomLabel, 1)
    else
        bottomLabel = GSE_GetStoredAxisLabel("bottom", "")
        bottomLabelOn = GSE_GetStoredAxisLabelOn("bottom", 0)
    endif
    if (strlen(leftLabel) > 0)
        leftLabel = GSE_LabelToFriendlyMarkup(leftLabel)
        GSE_SetStoredAxisLabel("left", leftLabel, 1)
    else
        leftLabel = GSE_GetStoredAxisLabel("left", "")
        leftLabelOn = GSE_GetStoredAxisLabelOn("left", 0)
    endif

    SetVariable sv_bottomLabel, win=GraphStyleEditor, value=_STR:bottomLabel
    SetVariable sv_leftLabel, win=GraphStyleEditor, value=_STR:leftLabel
    GSE_LoadAxisRange(winName_, "bottom", "sv_bottomMin", "sv_bottomMax")
    GSE_LoadAxisRange(winName_, "left", "sv_leftMin", "sv_leftMax")
    SetVariable sv_bottomTicks, win=GraphStyleEditor, value=_NUM:GSE_AxisNumber(bottomInfo, "bottom", "nticks", 5)
    SetVariable sv_leftTicks, win=GraphStyleEditor, value=_NUM:GSE_AxisNumber(leftInfo, "left", "nticks", 5)

    Variable bottomTick = GSE_AxisSettingNumber(winName_, bottomInfo, "bottom", "tick", 0)
    Variable leftTick = GSE_AxisSettingNumber(winName_, leftInfo, "left", "tick", 0)
    Variable bottomNoLabel = GSE_AxisSettingNumber(winName_, bottomInfo, "bottom", "noLabel", 0)
    Variable leftNoLabel = GSE_AxisSettingNumber(winName_, leftInfo, "left", "noLabel", 0)
    CheckBox cb_bottomTicks, win=GraphStyleEditor, value=((bottomTick != 3) && (bottomNoLabel == 0))
    CheckBox cb_leftTicks, win=GraphStyleEditor, value=((leftTick != 3) && (leftNoLabel == 0))
    CheckBox cb_axisStandoff, win=GraphStyleEditor, value=((GSE_AxisNumber(bottomInfo, "bottom", "standoff", 1) != 0) && (GSE_AxisNumber(leftInfo, "left", "standoff", 1) != 0))
    PopupMenu pm_bottomLabelOption, win=GraphStyleEditor, mode=GSE_AxisLabelPopupIndex(bottomLabel, bottomLabelOn)
    PopupMenu pm_leftLabelOption, win=GraphStyleEditor, mode=GSE_AxisLabelPopupIndex(leftLabel, leftLabelOn)
    GSE_LoadGraphSizeSettings(winName_)
End

Function GSE_LoadGraphSizeSettings(winName_)
    String winName_

    GetWindow $winName_, psize
    SetVariable sv_graphWidthCm, win=GraphStyleEditor, value=_NUM:GSE_PointsToCm(V_right - V_left)
    SetVariable sv_graphHeightCm, win=GraphStyleEditor, value=_NUM:GSE_PointsToCm(V_bottom - V_top)
End

Function GSE_LoadAxisRange(winName_, axisName, minControl, maxControl)
    String winName_, axisName, minControl, maxControl

    if (cmpstr(axisName, "bottom") == 0)
        GetAxis/Q/W=$winName_ bottom
    else
        GetAxis/Q/W=$winName_ left
    endif

    SetVariable $(minControl), win=GraphStyleEditor, value=_NUM:V_min
    SetVariable $(maxControl), win=GraphStyleEditor, value=_NUM:V_max
End

Function GSE_ApplyPanel()
    String winName_ = GSE_GetTargetGraph()
    if (strlen(winName_) == 0)
        DoAlert 0, "No target graph. Activate a graph and press Snap."
        return 1
    endif
    GSE_ClearTraceHighlight()

    String newGraphName = GSE_StringControlValue("sv_graphName")
    if ((strlen(newGraphName) > 0) && (cmpstr(newGraphName, winName_) != 0))
        DoWindow/F $winName_
        DoWindow/C $newGraphName
        winName_ = newGraphName
        GSE_SetTargetGraph(winName_)
    endif

    GSE_ApplyAxisSettings(winName_)
    GSE_ApplyTraceSettings(winName_)
    GSE_AcquireGraphSettings(winName_, 0)
    DoWindow/F GraphStyleEditor
    return 0
End

Function GSE_SaveSnapshot(winName_)
    String winName_

    String/G root:GSE_SnapGraphName = winName_
    Variable/G root:GSE_SnapValid = 1

    String/G root:GSE_SnapBottomLabel = GSE_StringControlValue("sv_bottomLabel")
    String/G root:GSE_SnapLeftLabel = GSE_StringControlValue("sv_leftLabel")
    Variable/G root:GSE_SnapLabelFontSize = GSE_NumericControlValueDefault("sv_labelFontSize", 16)
    Variable/G root:GSE_SnapBottomMin = GSE_NumericControlValueDefault("sv_bottomMin", 0)
    Variable/G root:GSE_SnapBottomMax = GSE_NumericControlValueDefault("sv_bottomMax", 1)
    Variable/G root:GSE_SnapLeftMin = GSE_NumericControlValueDefault("sv_leftMin", 0)
    Variable/G root:GSE_SnapLeftMax = GSE_NumericControlValueDefault("sv_leftMax", 1)
    Variable/G root:GSE_SnapGraphWidthCm = GSE_NumericControlValueDefault("sv_graphWidthCm", 0)
    Variable/G root:GSE_SnapGraphHeightCm = GSE_NumericControlValueDefault("sv_graphHeightCm", 0)
    Variable/G root:GSE_SnapBottomTicks = GSE_NumericControlValueDefault("sv_bottomTicks", 5)
    Variable/G root:GSE_SnapLeftTicks = GSE_NumericControlValueDefault("sv_leftTicks", 5)
    String/G root:GSE_SnapBottomLabelOption = GSE_StringControlValueDefault("pm_bottomLabelOption", "On")
    String/G root:GSE_SnapLeftLabelOption = GSE_StringControlValueDefault("pm_leftLabelOption", "On")

    ControlInfo/W=GraphStyleEditor cb_bottomTicks
    Variable/G root:GSE_SnapBottomTickMarks = V_value
    ControlInfo/W=GraphStyleEditor cb_leftTicks
    Variable/G root:GSE_SnapLeftTickMarks = V_value
    ControlInfo/W=GraphStyleEditor cb_axisStandoff
    Variable/G root:GSE_SnapAxisStandoff = V_value

    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE/Z traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    WAVE/Z traceMode = root:Packages:GSE:GSE_TraceMode
    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    WAVE/Z traceMarker = root:Packages:GSE:GSE_TraceMarker
    WAVE/Z traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    WAVE/Z traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    WAVE/Z traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    WAVE/Z traceXScale = root:Packages:GSE:GSE_TraceXScale
    WAVE/Z traceYScale = root:Packages:GSE:GSE_TraceYScale

    String traces = ""
    String modeList = ""
    String colorList = ""
    String visibleList = ""
    String markerList = ""
    String lineStyleList = ""
    String markerSizeList = ""
    String markerThickList = ""
    String scaleList = ""
    Variable i, n = 0
    if (WaveExists(traceNames))
        n = numpnts(traceNames)
        for (i = 0; i < n; i += 1)
            traces += traceNames[i] + ";"
            modeList += GSE_ModeString(traceMode[i]) + ";"
            colorList += num2str(traceR[i]) + "," + num2str(traceG[i]) + "," + num2str(traceB[i]) + ";"
            visibleList += num2str(traceVisible[i]) + ";"
            markerList += num2str(traceMarker[i]) + ";"
            lineStyleList += num2str(traceLineStyle[i]) + ";"
            markerSizeList += num2str(traceMarkerSize[i]) + ";"
            markerThickList += num2str(traceMarkerThick[i]) + ";"
            scaleList += num2str(traceXScale[i]) + "," + num2str(traceYScale[i]) + ";"
        endfor
    endif

    String/G root:GSE_SnapTraces = traces
    String/G root:GSE_SnapModes = modeList
    String/G root:GSE_SnapColors = colorList
    String/G root:GSE_SnapVisible = visibleList
    String/G root:GSE_SnapMarkers = markerList
    String/G root:GSE_SnapLineStyles = lineStyleList
    String/G root:GSE_SnapMarkerSizes = markerSizeList
    String/G root:GSE_SnapMarkerThicks = markerThickList
    String/G root:GSE_SnapScales = scaleList
End

Function GSE_RevertToSnapshot()
    NVAR/Z snapValid = root:GSE_SnapValid
    if (!NVAR_Exists(snapValid) || snapValid == 0)
        DoAlert 0, "No snapped state to revert to. Press Snap first."
        return 1
    endif

    String winName_ = GSE_GetTargetGraph()
    if (strlen(winName_) == 0)
        DoAlert 0, "No target graph to revert."
        return 1
    endif
    GSE_ClearTraceHighlight()

    SVAR snapGraphName = root:GSE_SnapGraphName
    if ((strlen(snapGraphName) > 0) && (cmpstr(snapGraphName, winName_) != 0))
        DoWindow/F $winName_
        DoWindow/C $snapGraphName
        winName_ = snapGraphName
        GSE_SetTargetGraph(winName_)
    endif

    GSE_RestoreAxisSnapshot(winName_)
    GSE_RestoreTraceSnapshot(winName_)
    GSE_AcquireGraphSettings(winName_, 0)
    DoWindow/F GraphStyleEditor
    return 0
End

Function GSE_RestoreAxisSnapshot(winName_)
    String winName_

    SVAR bottomLabel = root:GSE_SnapBottomLabel
    SVAR leftLabel = root:GSE_SnapLeftLabel
    NVAR labelFontSize = root:GSE_SnapLabelFontSize
    NVAR bottomMin = root:GSE_SnapBottomMin
    NVAR bottomMax = root:GSE_SnapBottomMax
    NVAR leftMin = root:GSE_SnapLeftMin
    NVAR leftMax = root:GSE_SnapLeftMax
    NVAR bottomTicks = root:GSE_SnapBottomTicks
    NVAR leftTicks = root:GSE_SnapLeftTicks
    NVAR graphWidthCm = root:GSE_SnapGraphWidthCm
    NVAR graphHeightCm = root:GSE_SnapGraphHeightCm
    SVAR bottomLabelOption = root:GSE_SnapBottomLabelOption
    SVAR leftLabelOption = root:GSE_SnapLeftLabelOption
    NVAR bottomTickMarks = root:GSE_SnapBottomTickMarks
    NVAR leftTickMarks = root:GSE_SnapLeftTickMarks
    NVAR axisStandoff = root:GSE_SnapAxisStandoff

    SetVariable sv_labelFontSize, win=GraphStyleEditor, value=_NUM:labelFontSize
    String formattedBottomLabel = GSE_FormatAxisLabel(bottomLabel)
    String formattedLeftLabel = GSE_FormatAxisLabel(leftLabel)
    String bottomLabelToApply = SelectString(GSE_AxisLabelEnabled(bottomLabelOption), "", formattedBottomLabel)
    String leftLabelToApply = SelectString(GSE_AxisLabelEnabled(leftLabelOption), "", formattedLeftLabel)
    Label/W=$winName_ bottom bottomLabelToApply
    Label/W=$winName_ left leftLabelToApply
    ModifyGraph/W=$winName_ fSize(bottom)=labelFontSize, fSize(left)=labelFontSize
    SetAxis/W=$winName_ bottom bottomMin, bottomMax
    SetAxis/W=$winName_ left leftMin, leftMax
    ModifyGraph/W=$winName_ nticks(bottom)=bottomTicks, nticks(left)=leftTicks
    ModifyGraph/W=$winName_ tick(bottom)=(bottomTickMarks ? 0 : 3), tick(left)=(leftTickMarks ? 0 : 3)
    ModifyGraph/W=$winName_ noLabel(bottom)=(bottomTickMarks ? 0 : 1), noLabel(left)=(leftTickMarks ? 0 : 1)
    ModifyGraph/W=$winName_ standoff(bottom)=axisStandoff, standoff(left)=axisStandoff
    GSE_ApplyGraphSize(winName_, graphWidthCm, graphHeightCm)
End

Function GSE_RestoreTraceSnapshot(winName_)
    String winName_

    SVAR snapTraces = root:GSE_SnapTraces
    SVAR snapModes = root:GSE_SnapModes
    SVAR snapColors = root:GSE_SnapColors
    SVAR snapVisible = root:GSE_SnapVisible
    SVAR snapMarkers = root:GSE_SnapMarkers
    SVAR/Z snapLineStyles = root:GSE_SnapLineStyles
    SVAR snapMarkerSizes = root:GSE_SnapMarkerSizes
    SVAR snapMarkerThicks = root:GSE_SnapMarkerThicks
    SVAR/Z snapScales = root:GSE_SnapScales
    String currentTraces = TraceNameList(winName_, ";", 1)
    String trace
    Variable i, n = ItemsInList(snapTraces)

    for (i = 0; i < n; i += 1)
        trace = StringFromList(i, snapTraces)
        if (WhichListItem(trace, currentTraces) >= 0)
            ModifyGraph/W=$winName_ mode($trace)=GSE_ModeValue(StringFromList(i, snapModes))
            GSE_SetTraceColor(winName_, trace, StringFromList(i, snapColors))
            ModifyGraph/W=$winName_ hideTrace($trace)=(!str2num(StringFromList(i, snapVisible)))
            ModifyGraph/W=$winName_ marker($trace)=str2num(StringFromList(i, snapMarkers))
            if (SVAR_Exists(snapLineStyles))
                if (i < ItemsInList(snapLineStyles))
                    GSE_ApplyTraceLineStyle(winName_, trace, GSE_ModeValue(StringFromList(i, snapModes)), str2num(StringFromList(i, snapLineStyles)))
                endif
            endif
            ModifyGraph/W=$winName_ msize($trace)=str2num(StringFromList(i, snapMarkerSizes))
            String scaleStr = "1,1"
            if (SVAR_Exists(snapScales))
                scaleStr = StringFromList(i, snapScales)
            endif
            ModifyGraph/W=$winName_ muloffset($trace)={GSE_TraceScaleComponent(scaleStr, 0),GSE_TraceScaleComponent(scaleStr, 1)}
            GSE_ApplyTraceOpaque(winName_, trace, GSE_ModeValue(StringFromList(i, snapModes)))
            GSE_ApplyTraceThick(winName_, trace, GSE_ModeValue(StringFromList(i, snapModes)), str2num(StringFromList(i, snapMarkerThicks)))
        endif
    endfor

    for (i = 0; i < n; i += 1)
        trace = StringFromList(i, snapTraces)
        currentTraces = TraceNameList(winName_, ";", 1)
        if (WhichListItem(trace, currentTraces) >= 0)
            ReorderTraces/W=$winName_ _back_, {$trace}
        endif
    endfor
End

Function GSE_ApplyAxisSettings(winName_)
    String winName_

    String bottomLabelFriendly = GSE_StringControlValue("sv_bottomLabel")
    String leftLabelFriendly = GSE_StringControlValue("sv_leftLabel")
    String bottomLabel = GSE_FormatAxisLabel(bottomLabelFriendly)
    String leftLabel = GSE_FormatAxisLabel(leftLabelFriendly)
    String bottomLabelOption = GSE_StringControlValueDefault("pm_bottomLabelOption", "On")
    String leftLabelOption = GSE_StringControlValueDefault("pm_leftLabelOption", "On")
    GSE_SetStoredAxisLabel("bottom", bottomLabelFriendly, GSE_AxisLabelEnabled(bottomLabelOption))
    GSE_SetStoredAxisLabel("left", leftLabelFriendly, GSE_AxisLabelEnabled(leftLabelOption))
    String bottomLabelToApply = SelectString(GSE_AxisLabelEnabled(bottomLabelOption), "", bottomLabel)
    String leftLabelToApply = SelectString(GSE_AxisLabelEnabled(leftLabelOption), "", leftLabel)
    Label/W=$winName_ bottom bottomLabelToApply
    Label/W=$winName_ left leftLabelToApply
    Variable labelFontSize = GSE_NumericControlValueDefault("sv_labelFontSize", 16)
    if ((numtype(labelFontSize) == 0) && (labelFontSize > 0))
        ModifyGraph/W=$winName_ fSize(bottom)=labelFontSize, fSize(left)=labelFontSize
    endif

    ControlInfo/W=GraphStyleEditor sv_bottomTicks
    Variable bottomTicks = V_value
    ControlInfo/W=GraphStyleEditor sv_leftTicks
    Variable leftTicks = V_value
    ControlInfo/W=GraphStyleEditor cb_bottomTicks
    Variable showBottomTicks = V_value
    ControlInfo/W=GraphStyleEditor cb_leftTicks
    Variable showLeftTicks = V_value
    ControlInfo/W=GraphStyleEditor cb_axisStandoff
    Variable axisStandoff = V_value

    Variable bottomMin = GSE_NumericControlValueDefault("sv_bottomMin", 0)
    Variable bottomMax = GSE_NumericControlValueDefault("sv_bottomMax", 1)
    Variable leftMin = GSE_NumericControlValueDefault("sv_leftMin", 0)
    Variable leftMax = GSE_NumericControlValueDefault("sv_leftMax", 1)
    Variable graphWidthCm = GSE_NumericControlValueDefault("sv_graphWidthCm", 0)
    Variable graphHeightCm = GSE_NumericControlValueDefault("sv_graphHeightCm", 0)

    if (numtype(bottomMin) == 0 && numtype(bottomMax) == 0 && bottomMin != bottomMax)
        SetAxis/W=$winName_ bottom bottomMin, bottomMax
    endif
    if (numtype(leftMin) == 0 && numtype(leftMax) == 0 && leftMin != leftMax)
        SetAxis/W=$winName_ left leftMin, leftMax
    endif

    ModifyGraph/W=$winName_ nticks(bottom)=bottomTicks, nticks(left)=leftTicks
    ModifyGraph/W=$winName_ tick(bottom)=(showBottomTicks ? 0 : 3), tick(left)=(showLeftTicks ? 0 : 3)
    ModifyGraph/W=$winName_ standoff(bottom)=axisStandoff, standoff(left)=axisStandoff
    ModifyGraph/W=$winName_ noLabel(bottom)=(showBottomTicks ? 0 : 1), noLabel(left)=(showLeftTicks ? 0 : 1)
    GSE_ApplyGraphSize(winName_, graphWidthCm, graphHeightCm)
End

Function GSE_ApplyGraphSize(winName_, widthCm, heightCm)
    String winName_
    Variable widthCm, heightCm

    if ((numtype(widthCm) == 0) && (numtype(heightCm) == 0) && (widthCm > 0) && (heightCm > 0))
        ModifyGraph/W=$winName_ width=GSE_CmToPoints(widthCm), height=GSE_CmToPoints(heightCm)
    endif
End

Function GSE_CmToPoints(cmValue)
    Variable cmValue
    return cmValue * 72 / 2.54
End

Function GSE_PointsToCm(pointValue)
    Variable pointValue
    return pointValue * 2.54 / 72
End

Function GSE_ApplyTraceSettings(winName_)
    String winName_
    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    WAVE/Z traceVisible = root:Packages:GSE:GSE_TraceShow
    WAVE/Z traceApplyMode = root:Packages:GSE:GSE_TraceApplyMode
    WAVE/Z traceMode = root:Packages:GSE:GSE_TraceMode
    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    WAVE/Z traceMarker = root:Packages:GSE:GSE_TraceMarker
    WAVE/Z traceLineStyle = root:Packages:GSE:GSE_TraceLineStyle
    WAVE/Z traceMarkerSize = root:Packages:GSE:GSE_TraceMarkerSize
    WAVE/Z traceMarkerThick = root:Packages:GSE:GSE_TraceMarkerThick
    WAVE/Z traceXScale = root:Packages:GSE:GSE_TraceXScale
    WAVE/Z traceYScale = root:Packages:GSE:GSE_TraceYScale
    if (!WaveExists(traceNames) || !WaveExists(traceVisible) || !WaveExists(traceMode) || !WaveExists(traceR) || !WaveExists(traceG) || !WaveExists(traceB) || !WaveExists(traceMarker) || !WaveExists(traceLineStyle) || !WaveExists(traceMarkerSize) || !WaveExists(traceMarkerThick) || !WaveExists(traceXScale) || !WaveExists(traceYScale))
        return 1
    endif

    Variable n = numpnts(traceNames)
    Variable i

    for (i = 0; i < n; i += 1)
        String trace = traceNames[i]
        String colorStr = num2str(traceR[i]) + "," + num2str(traceG[i]) + "," + num2str(traceB[i])

        Variable modeForStyle = traceMode[i]
        if (WaveExists(traceApplyMode) && traceApplyMode[i])
            ModifyGraph/W=$winName_ mode($trace)=traceMode[i]
        else
            modeForStyle = GSE_CurrentTraceMode(winName_, trace, traceMode[i])
        endif
        GSE_SetTraceColor(winName_, trace, colorStr)
        ModifyGraph/W=$winName_ hideTrace($trace)=(!traceVisible[i])
        ModifyGraph/W=$winName_ marker($trace)=traceMarker[i]
        GSE_ApplyTraceLineStyle(winName_, trace, modeForStyle, traceLineStyle[i])
        ModifyGraph/W=$winName_ msize($trace)=traceMarkerSize[i]
        ModifyGraph/W=$winName_ muloffset($trace)={traceXScale[i],traceYScale[i]}
        GSE_ApplyTraceOpaque(winName_, trace, modeForStyle)
        GSE_ApplyTraceThick(winName_, trace, modeForStyle, traceMarkerThick[i])
    endfor
    return 0
End

Function GSE_ApplyTraceOrder(winName_)
    String winName_
    WAVE/T/Z traceNames = root:Packages:GSE:GSE_TraceNames
    if (!WaveExists(traceNames))
        return 1
    endif

    Variable rank, n = numpnts(traceNames)
    for (rank = 0; rank < n; rank += 1)
        String trace = traceNames[rank]
        String currentTraces = TraceNameList(winName_, ";", 1)
        if (WhichListItem(trace, currentTraces) >= 0)
            ReorderTraces/W=$winName_ _back_, {$trace}
        endif
    endfor
    return 0
End

Function GSE_ModePopupIndex(winName_, trace)
    String winName_, trace
    String info = TraceInfo(winName_, trace, 0)
    Variable modeVal = GSE_TraceModeFromInfo(info, 0)
    return GSE_ModePopupIndexFromValue(modeVal)
End

Function GSE_ModePopupIndexFromValue(modeVal)
    Variable modeVal

    if (modeVal == 1)
        return 2
    elseif (modeVal == 2)
        return 3
    elseif (modeVal == 3)
        return 4
    elseif (modeVal == 4)
        return 5
    elseif (modeVal == 0)
        return 1
    endif
    return 1
End

Function/S GSE_ModeStringFromGraph(winName_, trace)
    String winName_, trace
    String info = TraceInfo(winName_, trace, 0)
    Variable modeVal = GSE_TraceModeFromInfo(info, 0)
    return GSE_ModeString(modeVal)
End

Function/S GSE_ModeString(modeVal)
    Variable modeVal

    if (modeVal == 3)
        return "Marker"
    elseif (modeVal == 4)
        return "Line+Marker"
    elseif (modeVal == 1)
        return "Bar"
    elseif (modeVal == 2)
        return "Dot"
    endif
    return "Line"
End

Function/S GSE_ModeDisplayString(modeVal)
    Variable modeVal
    if (!GSE_ModeSupported(modeVal))
        return "Unknown"
    endif
    return GSE_ModeString(modeVal)
End

Function GSE_ModeValue(modeStr)
    String modeStr
    if (cmpstr(modeStr, "Marker") == 0)
        return 3
    elseif (cmpstr(modeStr, "Line+Marker") == 0)
        return 4
    elseif (cmpstr(modeStr, "Bar") == 0)
        return 1
    elseif (cmpstr(modeStr, "Dot") == 0)
        return 2
    endif
    return 0
End

Function GSE_ModeSupported(modeVal)
    Variable modeVal
    return ((modeVal == 0) || (modeVal == 1) || (modeVal == 2) || (modeVal == 3) || (modeVal == 4))
End

Function GSE_CurrentTraceMode(winName_, trace, defaultMode)
    String winName_, trace
    Variable defaultMode

    String info = TraceInfo(winName_, trace, 0)
    return GSE_TraceModeFromInfo(info, defaultMode)
End

Function GSE_TraceModeFromInfo(info, defaultMode)
    String info
    Variable defaultMode

    String value = GSE_InfoValue(info, "mode(x)")
    if (strlen(value) == 0)
        value = GSE_InfoValue(info, "mode")
    endif
    if (strlen(value) == 0)
        return defaultMode
    endif
    return str2num(value)
End

Function GSE_MarkerControlsDisabled(modeVal)
    Variable modeVal
    return ((modeVal == 3) || (modeVal == 4)) ? 0 : 2
End

Function GSE_ThickControlDisabled(modeVal)
    Variable modeVal
    return ((modeVal == 0) || (modeVal == 1) || (modeVal == 3) || (modeVal == 4)) ? 0 : 2
End

Function GSE_LineStyleControlsDisabled(modeVal)
    Variable modeVal
    return ((modeVal == 0) || (modeVal == 1) || (modeVal == 4)) ? 0 : 2
End

Function GSE_ApplyTraceLineStyle(winName_, trace, modeVal, lineStyle)
    String winName_, trace
    Variable modeVal, lineStyle

    if ((modeVal == 0) || (modeVal == 1) || (modeVal == 4))
        ModifyGraph/W=$winName_ lstyle($trace)=lineStyle
    endif
End

Function GSE_ApplyTraceThick(winName_, trace, modeVal, thickValue)
    String winName_, trace
    Variable modeVal, thickValue

    if ((modeVal == 0) || (modeVal == 1))
        ModifyGraph/W=$winName_ lsize($trace)=thickValue
    elseif ((modeVal == 3) || (modeVal == 4))
        ModifyGraph/W=$winName_ mrkThick($trace)=thickValue
    endif
End

Function GSE_ApplyTraceOpaque(winName_, trace, modeVal)
    String winName_, trace
    Variable modeVal

    if ((modeVal == 3) || (modeVal == 4))
        ModifyGraph/W=$winName_ opaque($trace)=1
    endif
End

Function GSE_MarkerPopupIndex(markerVal)
    Variable markerVal
    return limit(markerVal + 1, 1, 63)
End

Function GSE_LineStylePopupIndex(lineStyleVal)
    Variable lineStyleVal
    return limit(lineStyleVal + 1, 1, 18)
End

Function GSE_TraceMarkerValue(winName_, trace)
    String winName_, trace
    return GSE_TraceNumberValue(winName_, trace, "marker(x)", 19)
End

Function GSE_TraceThickValue(winName_, trace, modeVal)
    String winName_, trace
    Variable modeVal

    String info = TraceInfo(winName_, trace, 0)
    return GSE_TraceThickFromInfo(info, modeVal)
End

Function GSE_TraceThickFromInfo(info, modeVal)
    String info
    Variable modeVal

    if ((modeVal == 0) || (modeVal == 1))
        return GSE_TraceNumberFromInfo(info, "lsize(x)", 1)
    elseif ((modeVal == 3) || (modeVal == 4))
        return GSE_TraceNumberFromInfo(info, "mrkThick(x)", 1)
    endif
    return 1
End

Function GSE_TraceNumberValue(winName_, trace, key, defaultValue)
    String winName_, trace, key
    Variable defaultValue

    String info = TraceInfo(winName_, trace, 0)
    return GSE_TraceNumberFromInfo(info, key, defaultValue)
End

Function GSE_TraceNumberFromInfo(info, key, defaultValue)
    String info, key
    Variable defaultValue

    String value = GSE_InfoValue(info, key)
    if (strlen(value) == 0)
        value = GSE_InfoValue(info, ReplaceString("(x)", key, ""))
    endif
    if (strlen(value) == 0)
        return defaultValue
    endif
    return str2num(value)
End

Function GSE_TracePairNumberFromInfo(info, key, index, defaultValue)
    String info, key
    Variable index, defaultValue

    String value = GSE_InfoValue(info, key)
    if (strlen(value) == 0)
        value = GSE_InfoValue(info, ReplaceString("(x)", key, ""))
    endif
    return GSE_TracePairComponent(value, index, defaultValue)
End

Function GSE_TracePairComponent(pairStr, index, defaultValue)
    String pairStr
    Variable index, defaultValue

    pairStr = ReplaceString("{", pairStr, "")
    pairStr = ReplaceString("}", pairStr, "")
    pairStr = ReplaceString("(", pairStr, "")
    pairStr = ReplaceString(")", pairStr, "")

    String value = StringFromList(index, pairStr, ",")
    if (strlen(value) == 0)
        return defaultValue
    endif

    Variable numericValue = str2num(value)
    if (numtype(numericValue) != 0)
        return defaultValue
    endif
    return numericValue
End

Function GSE_TraceScaleComponent(pairStr, index)
    String pairStr
    Variable index

    Variable value = GSE_TracePairComponent(pairStr, index, 1)
    if (value == 0)
        return 1
    endif
    return value
End

Function GSE_SetTraceColorControls(rowIndex, r, g, b)
    Variable rowIndex, r, g, b

    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    if (WaveExists(traceR) && rowIndex >= 0 && rowIndex < numpnts(traceR))
        traceR[rowIndex] = r
        traceG[rowIndex] = g
        traceB[rowIndex] = b
        PopupMenu pm_selectedColor, win=GraphStyleEditor, popColor=(r,g,b)
        GSE_UpdateTraceListRow(rowIndex)
    endif
End

Function/S GSE_TraceColorString(rowIndex)
    Variable rowIndex

    WAVE/Z traceR = root:Packages:GSE:GSE_TraceR
    WAVE/Z traceG = root:Packages:GSE:GSE_TraceG
    WAVE/Z traceB = root:Packages:GSE:GSE_TraceB
    if (WaveExists(traceR) && rowIndex >= 0 && rowIndex < numpnts(traceR))
        return num2str(traceR[rowIndex]) + "," + num2str(traceG[rowIndex]) + "," + num2str(traceB[rowIndex])
    endif
    return "0,0,0"
End

Function/S GSE_TraceRGBString(winName_, trace)
    String winName_, trace

    String info = TraceInfo(winName_, trace, 0)
    return GSE_TraceRGBStringFromInfo(info)
End

Function/S GSE_TraceRGBStringFromInfo(info)
    String info

    String rgbStr = GSE_InfoValue(info, "rgb(x)")
    if (strlen(rgbStr) == 0)
        rgbStr = GSE_InfoValue(info, "rgb")
    endif
    if (strlen(rgbStr) == 0)
        return "0,0,0"
    endif

    return num2str(GSE_RGBComponent(rgbStr, 0)) + "," + num2str(GSE_RGBComponent(rgbStr, 1)) + "," + num2str(GSE_RGBComponent(rgbStr, 2))
End

Function GSE_AxisLabelPopupIndex(labelText, noLabelValue)
    String labelText
    Variable noLabelValue

    if ((noLabelValue == 0) || (strlen(labelText) == 0))
        return 2
    endif
    return 1
End

Function GSE_AxisLabelEnabled(labelOption)
    String labelOption
    return (cmpstr(labelOption, "Off") != 0)
End

Function GSE_SetStoredAxisLabel(axisName, labelText, labelOn)
    String axisName, labelText
    Variable labelOn

    NewDataFolder/O root:Packages
    NewDataFolder/O root:Packages:GSE

    if (cmpstr(axisName, "bottom") == 0)
        String/G root:Packages:GSE:GSE_StoredBottomAxisLabel = labelText
        Variable/G root:Packages:GSE:GSE_StoredBottomAxisLabelOn = labelOn
    else
        String/G root:Packages:GSE:GSE_StoredLeftAxisLabel = labelText
        Variable/G root:Packages:GSE:GSE_StoredLeftAxisLabelOn = labelOn
    endif
End

Function/S GSE_GetStoredAxisLabel(axisName, defaultValue)
    String axisName, defaultValue

    if (cmpstr(axisName, "bottom") == 0)
        SVAR/Z bottomLabelText = root:Packages:GSE:GSE_StoredBottomAxisLabel
        if (SVAR_Exists(bottomLabelText))
            return bottomLabelText
        endif
    else
        SVAR/Z leftLabelText = root:Packages:GSE:GSE_StoredLeftAxisLabel
        if (SVAR_Exists(leftLabelText))
            return leftLabelText
        endif
    endif
    return defaultValue
End

Function GSE_GetStoredAxisLabelOn(axisName, defaultValue)
    String axisName
    Variable defaultValue

    if (cmpstr(axisName, "bottom") == 0)
        NVAR/Z bottomLabelOn = root:Packages:GSE:GSE_StoredBottomAxisLabelOn
        if (NVAR_Exists(bottomLabelOn))
            return bottomLabelOn
        endif
    else
        NVAR/Z leftLabelOn = root:Packages:GSE:GSE_StoredLeftAxisLabelOn
        if (NVAR_Exists(leftLabelOn))
            return leftLabelOn
        endif
    endif
    return defaultValue
End

Function GSE_RGBComponent(rgbStr, index)
    String rgbStr
    Variable index

    rgbStr = ReplaceString("(", rgbStr, "")
    rgbStr = ReplaceString(")", rgbStr, "")
    rgbStr = ReplaceString("{", rgbStr, "")
    rgbStr = ReplaceString("}", rgbStr, "")

    String item = StringFromList(index, rgbStr, ",")
    if (strlen(item) == 0)
        return 0
    endif
    return str2num(item)
End

Function/S GSE_AxisString(axisInfo, axisName, key, defaultValue)
    String axisInfo, axisName, key, defaultValue
    String value = GSE_AxisValue(axisInfo, axisName, key)
    if (strlen(value) == 0)
        return defaultValue
    endif
    return value
End

Function/S GSE_AxisLabelFromRecreation(winName_, axisName)
    String winName_, axisName
    String recreation = WinRecreation(winName_, 0)
    Variable n = ItemsInList(recreation, "\r")
    Variable i

    for (i = 0; i < n; i += 1)
        String line = StringFromList(i, recreation, "\r")
        if ((strsearch(line, "Label ", 0) >= 0) && (strsearch(line, axisName, 0) >= 0))
            Variable firstQuote = strsearch(line, "\"", 0)
            if (firstQuote >= 0)
                Variable secondQuote = strsearch(line, "\"", firstQuote + 1)
                if (secondQuote > firstQuote)
                    return line[firstQuote + 1, secondQuote - 1]
                endif
            endif
        endif
    endfor

    return ""
End

Function/S GSE_StringControlValue(controlName)
    String controlName
    return GSE_StringControlValueDefault(controlName, "")
End

Function/S GSE_StringControlValueDefault(controlName, defaultValue)
    String controlName, defaultValue
    String value = ""

    ControlInfo/W=GraphStyleEditor $controlName
    if (V_flag != 0)
        value = S_value
    endif

    if (strlen(value) == 0)
        value = defaultValue
    endif

    return value
End

Function/S GSE_FormatAxisLabel(labelText)
    String labelText

    Variable labelFontSize = GSE_NumericControlValueDefault("sv_labelFontSize", 16)

    labelText = GSE_ReplaceBraceMarkup(labelText, "*{", "\\f02", "\\f]0")
    labelText = GSE_ReplaceBraceMarkup(labelText, "^{", "\\S", "\\M")
    labelText = GSE_ReplaceBraceMarkup(labelText, "_{", "\\B", "\\M")

    if (labelFontSize > 0)
        labelText = "\\Z" + num2str(labelFontSize) + labelText
    endif

    return labelText
End

Function/S GSE_LabelToFriendlyMarkup(labelText)
    String labelText

    labelText = GSE_NormalizeLabelBackslashes(labelText)
    labelText = GSE_RemoveFontSizeMarkup(labelText)
    labelText = GSE_ReplacePairMarkup(labelText, "\\f02", "\\f]0", "*{", "}")
    labelText = GSE_ReplacePairMarkup(labelText, "\\S", "\\M", "^{", "}")
    labelText = GSE_ReplacePairMarkup(labelText, "\\B", "\\M", "_{", "}")

    return labelText
End

Function/S GSE_NormalizeLabelBackslashes(labelText)
    String labelText

    do
        String normalized = ReplaceString("\\\\", labelText, "\\")
        if (cmpstr(normalized, labelText) == 0)
            break
        endif
        labelText = normalized
    while (1)

    return labelText
End

Function/S GSE_RemoveFontSizeMarkup(labelText)
    String labelText

    if (strsearch(labelText, "\\Z", 0) != 0)
        return labelText
    endif

    Variable pos = 2
    do
        if (pos >= strlen(labelText))
            return ""
        endif

        String ch = labelText[pos, pos]
        if ((cmpstr(ch, "0") < 0) || (cmpstr(ch, "9") > 0))
            break
        endif
        pos += 1
    while (1)

    return labelText[pos, strlen(labelText) - 1]
End

Function GSE_LabelFontSize(labelText, defaultValue)
    String labelText
    Variable defaultValue

    if (strsearch(labelText, "\\Z", 0) != 0)
        return defaultValue
    endif

    Variable pos = 2
    String sizeText = ""
    do
        if (pos >= strlen(labelText))
            break
        endif

        String ch = labelText[pos, pos]
        if ((cmpstr(ch, "0") < 0) || (cmpstr(ch, "9") > 0))
            break
        endif

        sizeText += ch
        pos += 1
    while (1)

    if (strlen(sizeText) == 0)
        return defaultValue
    endif

    Variable sizeValue = str2num(sizeText)
    if (numtype(sizeValue) != 0)
        return defaultValue
    endif
    return sizeValue
End

Function/S GSE_ReplacePairMarkup(text, igorOpenToken, igorCloseToken, friendlyOpenToken, friendlyCloseToken)
    String text, igorOpenToken, igorCloseToken, friendlyOpenToken, friendlyCloseToken
    Variable searchStart = 0

    do
        Variable openPos = strsearch(text, igorOpenToken, searchStart)
        if (openPos < 0)
            break
        endif

        Variable contentStart = openPos + strlen(igorOpenToken)
        Variable closePos = strsearch(text, igorCloseToken, contentStart)
        if (closePos < 0)
            break
        endif

        String beforeText = ""
        if (openPos > 0)
            beforeText = text[0, openPos - 1]
        endif

        String markedText = text[contentStart, closePos - 1]
        String afterText = ""
        if (closePos + strlen(igorCloseToken) <= strlen(text) - 1)
            afterText = text[closePos + strlen(igorCloseToken), strlen(text) - 1]
        endif

        text = beforeText + friendlyOpenToken + markedText + friendlyCloseToken + afterText
        searchStart = openPos + strlen(friendlyOpenToken) + strlen(markedText) + strlen(friendlyCloseToken)
    while (1)

    return text
End

Function/S GSE_ReplaceBraceMarkup(text, openToken, igorOpenToken, igorCloseToken)
    String text, openToken, igorOpenToken, igorCloseToken
    Variable searchStart = 0

    do
        Variable openPos = strsearch(text, openToken, searchStart)
        if (openPos < 0)
            break
        endif

        Variable contentStart = openPos + strlen(openToken)
        Variable closePos = strsearch(text, "}", contentStart)
        if (closePos < 0)
            break
        endif

        String beforeText = ""
        if (openPos > 0)
            beforeText = text[0, openPos - 1]
        endif

        String markedText = text[contentStart, closePos - 1]
        String afterText = ""
        if (closePos < strlen(text) - 1)
            afterText = text[closePos + 1, strlen(text) - 1]
        endif

        text = beforeText + igorOpenToken + markedText + igorCloseToken + afterText
        searchStart = openPos + strlen(igorOpenToken) + strlen(markedText) + strlen(igorCloseToken)
    while (1)

    return text
End

Function GSE_NumericControlValueDefault(controlName, defaultValue)
    String controlName
    Variable defaultValue

    ControlInfo/W=GraphStyleEditor $controlName
    if (V_flag == 0)
        return defaultValue
    endif
    if (numtype(V_value) != 0)
        return defaultValue
    endif
    return V_value
End

Function GSE_AxisNumber(axisInfo, axisName, key, defaultValue)
    String axisInfo, axisName, key
    Variable defaultValue
    String value = GSE_AxisValue(axisInfo, axisName, key)
    if (strlen(value) == 0)
        return defaultValue
    endif

    Variable numericValue = str2num(value)
    if (numtype(numericValue) != 0)
        return defaultValue
    endif
    return numericValue
End

Function GSE_AxisSettingNumber(winName_, axisInfo, axisName, key, defaultValue)
    String winName_, axisInfo, axisName, key
    Variable defaultValue

    String value = GSE_AxisValue(axisInfo, axisName, key)
    if (strlen(value) == 0)
        value = GSE_ModifyGraphValueFromRecreation(winName_, key + "(" + axisName + ")")
    endif
    if (strlen(value) == 0)
        value = GSE_ModifyGraphValueFromRecreation(winName_, key)
    endif
    if (strlen(value) == 0)
        return defaultValue
    endif

    Variable numericValue = str2num(value)
    if (numtype(numericValue) != 0)
        return defaultValue
    endif
    return numericValue
End

Function/S GSE_ModifyGraphValueFromRecreation(winName_, key)
    String winName_, key

    String recreation = WinRecreation(winName_, 0)
    Variable n = ItemsInList(recreation, "\r")
    Variable i

    for (i = 0; i < n; i += 1)
        String line = StringFromList(i, recreation, "\r")
        if (strsearch(line, "ModifyGraph", 0) >= 0)
            Variable keyPos = strsearch(line, key + "=", 0)
            if (keyPos >= 0)
                Variable valueStart = keyPos + strlen(key) + 1
                Variable valueEnd = strsearch(line, ",", valueStart)
                if (valueEnd < 0)
                    valueEnd = strlen(line)
                endif
                return line[valueStart, valueEnd - 1]
            endif
        endif
    endfor

    return ""
End

Function/S GSE_AxisValue(axisInfo, axisName, key)
    String axisInfo, axisName, key
    String axisShort = "x"
    if (cmpstr(axisName, "left") == 0)
        axisShort = "y"
    endif

    String value = GSE_InfoValue(axisInfo, key + "(" + axisName + ")")
    if (strlen(value) > 0)
        return value
    endif

    value = GSE_InfoValue(axisInfo, key + "(" + axisShort + ")")
    if (strlen(value) > 0)
        return value
    endif

    return GSE_InfoValue(axisInfo, key)
End

Function/S GSE_InfoValue(info, key)
    String info, key
    String value = StringByKey(key, info, "=")
    if (strlen(value) > 0)
        return value
    endif

    value = StringByKey(key, info, ":")
    if (strlen(value) > 0)
        return value
    endif

    String upperKey = UpperStr(key)
    value = StringByKey(upperKey, info, "=")
    if (strlen(value) > 0)
        return value
    endif

    value = StringByKey(upperKey, info, ":")
    if (strlen(value) > 0)
        return value
    endif

    return ""
End

Function GSE_TraceVisible(winName_, trace)
    String winName_, trace
    String info = TraceInfo(winName_, trace, 0)
    return GSE_TraceVisibleFromInfo(info)
End

Function GSE_TraceVisibleFromInfo(info)
    String info

    String hideStr = StringByKey("hideTrace(x)", info, "=")
    if (strlen(hideStr) == 0)
        hideStr = StringByKey("hideTrace", info, "=")
    endif
    Variable hideVal = str2num(hideStr)
    if ((numtype(hideVal) == 0) && (hideVal > 0))
        return 0
    endif
    return 1
End

Function GSE_SetTraceColor(winName_, trace, colorStr)
    String winName_, trace, colorStr

    if (strsearch(colorStr, ",", 0) >= 0)
        Variable r = GSE_RGBComponent(colorStr, 0)
        Variable g = GSE_RGBComponent(colorStr, 1)
        Variable b = GSE_RGBComponent(colorStr, 2)
        ModifyGraph/W=$winName_ rgb($trace)=(r,g,b)
    elseif (cmpstr(colorStr, "Red") == 0)
        ModifyGraph/W=$winName_ rgb($trace)=(65535,0,0)
    elseif (cmpstr(colorStr, "Blue") == 0)
        ModifyGraph/W=$winName_ rgb($trace)=(0,0,65535)
    elseif (cmpstr(colorStr, "Green") == 0)
        ModifyGraph/W=$winName_ rgb($trace)=(0,45000,0)
    elseif (cmpstr(colorStr, "Orange") == 0)
        ModifyGraph/W=$winName_ rgb($trace)=(65535,32768,0)
    elseif (cmpstr(colorStr, "Purple") == 0)
        ModifyGraph/W=$winName_ rgb($trace)=(32768,0,65535)
    elseif (cmpstr(colorStr, "Gray") == 0)
        ModifyGraph/W=$winName_ rgb($trace)=(32768,32768,32768)
    else
        ModifyGraph/W=$winName_ rgb($trace)=(0,0,0)
    endif
End

Function GSE_ThinTrace(winName_, trace, step)
    String winName_, trace
    Variable step

    WAVE/Z yWave = TraceNameToWaveRef(winName_, trace)
    if (!WaveExists(yWave))
        DoAlert 0, "The selected trace wave was not found."
        return 1
    endif

    WAVE/Z xWave = XWaveRefFromTrace(winName_, trace)
    String yThinPath = GSE_ThinWaveToSibling(yWave, step)
    if (strlen(yThinPath) == 0)
        return 1
    endif

    String xThinPath = ""
    if (WaveExists(xWave))
        xThinPath = GSE_ThinWaveToSibling(xWave, step)
    endif

    String appendCmd = "AppendToGraph/W=" + winName_ + GSE_TraceAxisAppendFlags(winName_, trace) + " " + yThinPath
    if (strlen(xThinPath) > 0)
        appendCmd += " vs " + xThinPath
    endif
    Execute appendCmd

    WAVE thinYWave = $yThinPath
    String thinTrace = NameOfWave(thinYWave)
    ModifyGraph/W=$winName_ hideTrace($trace)=1
    GSE_CopyTraceStyle(winName_, trace, thinTrace)
    return 0
End

Function/S GSE_ThinWaveToSibling(srcWave, step)
    WAVE srcWave
    Variable step

    Variable n = numpnts(srcWave)
    if (n <= 0)
        return ""
    endif

    Variable m = floor((n - 1) / step) + 1
    String srcName = NameOfWave(srcWave)
    String destName = CleanupName(srcName + "_thin" + num2str(step), 0)
    String dfPath = GetWavesDataFolder(srcWave, 1)
    String destPath = dfPath + destName

    Make/O/N=(m) $destPath
    WAVE destWave = $destPath

    Variable i
    for (i = 0; i < m; i += 1)
        destWave[i] = srcWave[i * step]
    endfor
    String unitStr = WaveUnits(srcWave, 0)
    SetScale/P x, DimOffset(srcWave, 0), DimDelta(srcWave, 0) * step, unitStr, destWave

    return GetWavesDataFolder(destWave, 2)
End

Function/S GSE_TraceAxisAppendFlags(winName_, trace)
    String winName_, trace

    String info = TraceInfo(winName_, trace, 0)
    String axisFlags = ""
    String yAxis = GSE_InfoValue(info, "YAXIS")
    String xAxis = GSE_InfoValue(info, "XAXIS")

    if (strlen(yAxis) > 0 && cmpstr(yAxis, "left") != 0)
        axisFlags += "/L=" + yAxis
    endif
    if (strlen(xAxis) > 0 && cmpstr(xAxis, "bottom") != 0)
        axisFlags += "/B=" + xAxis
    endif

    return axisFlags
End

Function GSE_CopyTraceStyle(winName_, srcTrace, destTrace)
    String winName_, srcTrace, destTrace

    String info = TraceInfo(winName_, srcTrace, 0)
    Variable modeVal = GSE_TraceModeFromInfo(info, 0)
    Variable markerVal = GSE_TraceNumberFromInfo(info, "marker(x)", 19)
    Variable lineStyle = GSE_TraceNumberFromInfo(info, "lstyle(x)", 0)
    Variable markerSize = GSE_TraceNumberFromInfo(info, "msize(x)", 5)
    Variable markerThick = GSE_TraceNumberFromInfo(info, "mrkThick(x)", 1)
    Variable xScale = GSE_TracePairNumberFromInfo(info, "muloffset(x)", 0, 1)
    Variable yScale = GSE_TracePairNumberFromInfo(info, "muloffset(x)", 1, 1)
    if (xScale == 0)
        xScale = 1
    endif
    if (yScale == 0)
        yScale = 1
    endif
    String rgbStr = GSE_TraceRGBStringFromInfo(info)

    ModifyGraph/W=$winName_ mode($destTrace)=modeVal
    ModifyGraph/W=$winName_ marker($destTrace)=markerVal
    GSE_ApplyTraceLineStyle(winName_, destTrace, modeVal, lineStyle)
    ModifyGraph/W=$winName_ msize($destTrace)=markerSize
    ModifyGraph/W=$winName_ mrkThick($destTrace)=markerThick
    ModifyGraph/W=$winName_ muloffset($destTrace)={xScale,yScale}
    GSE_ApplyTraceOpaque(winName_, destTrace, modeVal)
    GSE_SetTraceColor(winName_, destTrace, rgbStr)
End
