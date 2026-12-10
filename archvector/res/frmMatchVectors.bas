Option Explicit

' The Match Vectors window. Numbers are in the document's units (the
' label shows which) and degrees, counted counterclockwise from the
' direction of the x axis.

Private Function SelRange() As ShapeRange
    ActiveDocument.Unit = cdrMillimeter
    Set SelRange = ActiveSelectionRange
End Function

Private Sub RefreshCounts()
    Dim ns As Long, nt As Long
    ns = CountTagged(TAG_SRC)
    nt = CountTagged(TAG_TGT)
    txtSourceCount.Text = CStr(ns)
    txtTargetCount.Text = CStr(nt)
    If ns > 0 Then txtSourceCount.BackColor = 9498256 Else txtSourceCount.BackColor = 10551295
    If nt > 0 Then txtTargetCount.BackColor = 9498256 Else txtTargetCount.BackColor = 10551295
    cmdFindSource.Enabled = (ns > 0)
    cmdFindTarget.Enabled = (nt > 0)
    cmdMatch.Enabled = (ns > 0 And nt > 0)
    cmdMSVL.Enabled = (ns > 0)
    lblUnits.Caption = UnitName
    lblUnits2.Caption = UnitName
    lblUnits3.Caption = UnitName
    lblUnits4.Caption = UnitName
    cmdRecall.Enabled = Not (SR_Last Is Nothing)
End Sub

Private Function NumText(ByVal x As Double) As String
    If x = Int(x) Then
        NumText = Format(x, "0")
    Else
        NumText = Format(x, "0.####")
    End If
End Function

Private Sub UserForm_Initialize()
    FormOpen = True
    chkDelSource.Value = True
    chkDelTarget.Value = True
    RefreshCounts
    cmdTabTuner.Enabled = False
End Sub

' Runs when the selection changes: the length and angle are read by themselves.
Private Sub UserForm_SelectionChange()
    Dim v As ShapeRange, x0 As Double, y0 As Double, l As Double, a As Double
    ActiveDocument.Unit = cdrMillimeter
    Set v = SelVectors
    If v.Count > 0 Then
        VectorData v(1), x0, y0, l, a
        txtLength.Text = NumText(l)
        txtAngle.Text = NumText(a)
    End If
End Sub

Private Sub UserForm_Terminate()
    FormOpen = False
End Sub

' Only the selection's vectors (lines of two nodes).
Private Function SelVectors() As ShapeRange
    Dim sr As ShapeRange, s As Shape, v As ShapeRange
    Set v = ActiveDocument.CreateShapeRangeFromArray()
    Set sr = SelRange
    For Each s In sr
        If IsVector(s) Then v.Add s
    Next s
    Set SelVectors = v
End Function

Private Function NeedVectors(ByVal v As ShapeRange) As Boolean
    NeedVectors = (v.Count > 0)
    If Not NeedVectors Then
        MsgBox "Select a line of two nodes first.", vbExclamation, "Match Vectors"
    End If
End Function

' ------------------------------------------------------ store / recall

Private Sub cmdStore_Click()
    Set SR_Last = SelRange
    RefreshCounts
End Sub

Private Sub cmdAddToStored_Click()
    If SR_Last Is Nothing Then
        Set SR_Last = SelRange
    Else
        SR_Last.AddRange SelRange
    End If
    RefreshCounts
End Sub

Private Sub cmdRecall_Click()
    If Not SR_Last Is Nothing Then SR_Last.CreateSelection
End Sub

' ---------------------------------------------------------- tagging

Private Sub cmdTagSource_Click()
    Dim v As ShapeRange
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Set Source Vector"
    Retag TAG_SRC, TAG_OLD_SRC
    v(1).Name = TAG_SRC
    ActiveDocument.EndCommandGroup
    RefreshCounts
End Sub

Private Sub cmdTagTarget_Click()
    Dim v As ShapeRange, s As Shape
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Set Target Vector"
    If chkMulti.Value Then
        For Each s In v
            s.Name = TAG_TGT
        Next s
    Else
        Retag TAG_TGT, TAG_OLD_TGT
        v(1).Name = TAG_TGT
    End If
    ActiveDocument.EndCommandGroup
    RefreshCounts
End Sub

Private Sub SelectTagged(ByVal tag As String)
    Dim sr As ShapeRange
    Set sr = FindTagged(tag)
    If sr.Count > 0 Then sr.CreateSelection
End Sub

Private Sub cmdFindSource_Click()
    SelectTagged TAG_SRC
End Sub

Private Sub cmdFindTarget_Click()
    SelectTagged TAG_TGT
End Sub

Private Sub cmdFindOldSource_Click()
    SelectTagged TAG_OLD_SRC
End Sub

Private Sub cmdFindOldTarget_Click()
    SelectTagged TAG_OLD_TGT
End Sub

Private Sub cmdClearSource_Click()
    ClearTag TAG_SRC
    RefreshCounts
End Sub

Private Sub cmdClearTarget_Click()
    ClearTag TAG_TGT
    RefreshCounts
End Sub

' ------------------------------------------------------ quick vectors

Private Sub QuickVectors(ByVal mode As Long)
    Dim v As ShapeRange, d As Shape, x0 As Double, y0 As Double, l As Double, a As Double
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Quick Vectors"
    Retag TAG_SRC, TAG_OLD_SRC
    v(1).Name = TAG_SRC
    Set d = v(1).Duplicate
    VectorData v(1), x0, y0, l, a
    If mode = 1 Then SetVectorLengthAngle d, l, 0
    If mode = 2 Then SetVectorLengthAngle d, l, 90
    Retag TAG_TGT, TAG_OLD_TGT
    d.Name = TAG_TGT
    d.CreateSelection
    ActiveDocument.EndCommandGroup
    RefreshCounts
End Sub

Private Sub cmdQuickHoriz_Click()
    QuickVectors 1
End Sub

Private Sub cmdQuickVert_Click()
    QuickVectors 2
End Sub

Private Sub cmdQuickDuplicate_Click()
    QuickVectors 0
End Sub

' --------------------------------------------------------- the tuner

Private Sub cmdLoadVector_Click()
    Dim v As ShapeRange, x0 As Double, y0 As Double, l As Double, a As Double
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    VectorData v(1), x0, y0, l, a
    txtLength.Text = NumText(l)
    txtAngle.Text = NumText(a)
End Sub

Private Sub cmdApplyVector_Click()
    Dim v As ShapeRange, s As Shape
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Tune Vector(s)"
    For Each s In v
        If Trim(txtLength.Text) <> "" And Trim(txtAngle.Text) <> "" Then
            SetVectorLengthAngle s, Num(txtLength.Text, 0), Num(txtAngle.Text, 0)
        ElseIf Trim(txtLength.Text) <> "" Then
            SetVectorLength s, Num(txtLength.Text, 0)
        ElseIf Trim(txtAngle.Text) <> "" Then
            SetVectorAngle s, Num(txtAngle.Text, 0)
        End If
    Next s
    ActiveDocument.EndCommandGroup
End Sub

Private Sub Turn(ByVal sign As Double)
    Dim v As ShapeRange, s As Shape, x0 As Double, y0 As Double, l As Double, a As Double
    Dim stepA As Double
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    stepA = 15
    ActiveDocument.BeginCommandGroup "MV Rotate Vector"
    For Each s In v
        VectorData s, x0, y0, l, a
        ' To the next multiple of the step in that direction.
        If sign > 0 Then
            a = stepA * (Int(a / stepA + 0.000001) + 1)
        Else
            a = stepA * (-Int(-a / stepA + 0.000001) - 1)
        End If
        If a >= 360 Then a = a - 360
        If a < 0 Then a = a + 360
        SetVectorAngle s, a
    Next s
    ActiveDocument.EndCommandGroup
End Sub

Private Sub cmdCCW_Click()
    Turn 1
End Sub

Private Sub cmdCW_Click()
    Turn -1
End Sub

Private Sub cmdReverse_Click()
    Dim v As ShapeRange, s As Shape
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Reverse"
    For Each s In v
        ReverseVector s
    Next s
    ActiveDocument.EndCommandGroup
End Sub

' Match the length of the source vector.
Private Sub cmdMSVL_Click()
    Dim v As ShapeRange, s As Shape, src As Shape, x0 As Double, y0 As Double, l As Double, a As Double
    Set src = FirstTagged(TAG_SRC)
    If src Is Nothing Then
        MsgBox "There is no source vector.", vbExclamation, "Match Vectors"
        Exit Sub
    End If
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    VectorData src, x0, y0, l, a
    ActiveDocument.BeginCommandGroup "MV Match Source Vector Length"
    For Each s In v
        If s.StaticID <> src.StaticID Then SetVectorLength s, l
    Next s
    ActiveDocument.EndCommandGroup
End Sub

' ------------------------------------------------ relative and random

Private Sub cmdApplyLengthRel_Click()
    Dim v As ShapeRange, s As Shape, x0 As Double, y0 As Double, l As Double, a As Double
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    If Trim(txtLengthRel.Text) = "" Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Relative Length"
    For Each s In v
        VectorData s, x0, y0, l, a
        SetVectorLength s, l * Num(txtLengthRel.Text, 100) / 100
    Next s
    ActiveDocument.EndCommandGroup
End Sub

Private Sub cmdApplyAngleRel_Click()
    Dim v As ShapeRange, s As Shape, x0 As Double, y0 As Double, l As Double, a As Double
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    If Trim(txtAngleRel.Text) = "" Then Exit Sub
    ActiveDocument.BeginCommandGroup "MV Relative Angle"
    For Each s In v
        VectorData s, x0, y0, l, a
        a = a + Num(txtAngleRel.Text, 0)
        If a >= 360 Then a = a - 360
        If a < 0 Then a = a + 360
        SetVectorAngle s, a
    Next s
    ActiveDocument.EndCommandGroup
End Sub

' ------------------------------------------------------------- tabs

Private Sub ShowTab(ByVal n As Long)
    Dim t As Boolean, r As Boolean, d As Boolean
    t = (n = 1): r = (n = 2): d = (n = 3)
    cmdCCW.Visible = t: cmdCW.Visible = t: cmdReverse.Visible = t: cmdMSVL.Visible = t
    lblLen.Visible = t: txtLength.Visible = t: lblUnits.Visible = t
    lblAng.Visible = t: txtAngle.Visible = t: lblDeg.Visible = t
    cmdApplyVector.Visible = t
    lblLR.Visible = r: txtLengthRel.Visible = r: cmdApplyLengthRel.Visible = r
    lblAR.Visible = r: txtAngleRel.Visible = r: cmdApplyAngleRel.Visible = r
    lblLM.Visible = d: txtLenMin.Visible = d: lblLM2.Visible = d: txtLenMax.Visible = d
    lblUnits2.Visible = d: chkLenRel.Visible = d
    lblAM.Visible = d: txtAngMin.Visible = d: lblAM2.Visible = d: txtAngMax.Visible = d
    lblDeg2.Visible = d: chkAngRel.Visible = d
    cmdRandLength.Visible = d: cmdRandAngle.Visible = d: cmdRandBoth.Visible = d
    cmdTabTuner.Enabled = Not t
    cmdTabRel.Enabled = Not r
    cmdTabRand.Enabled = Not d
End Sub

Private Sub cmdTabTuner_Click()
    ShowTab 1
End Sub

Private Sub cmdTabRel_Click()
    ShowTab 2
End Sub

Private Sub cmdTabRand_Click()
    ShowTab 3
End Sub

Private Sub RandomApply(ByVal doLength As Boolean, ByVal doAngle As Boolean)
    Dim v As ShapeRange, s As Shape, x0 As Double, y0 As Double, l As Double, a As Double
    Dim lmin As Double, lmax As Double, amin As Double, amax As Double
    Set v = SelVectors
    If Not NeedVectors(v) Then Exit Sub
    lmin = Num(txtLenMin.Text, 0)
    lmax = Num(txtLenMax.Text, 0)
    amin = Num(txtAngMin.Text, 0)
    amax = Num(txtAngMax.Text, 0)
    If (doLength And lmin > lmax) Or (doAngle And amin > amax) Then
        MsgBox "The maximum must be at least the minimum.", vbExclamation, "Match Vectors"
        Exit Sub
    End If
    Randomize
    ActiveDocument.BeginCommandGroup "MV Random"
    For Each s In v
        VectorData s, x0, y0, l, a
        If doLength Then
            If chkLenRel.Value Then
                l = l * Rnd2(lmin, lmax) / 100
            Else
                l = Rnd2(lmin, lmax)
            End If
        End If
        If doAngle Then
            If chkAngRel.Value Then
                a = a + Rnd2(amin, amax)
            Else
                a = Rnd2(amin, amax)
            End If
            If a >= 360 Then a = a - 360
            If a < 0 Then a = a + 360
        End If
        SetVectorLengthAngle s, l, a
    Next s
    ActiveDocument.EndCommandGroup
End Sub

Private Sub cmdRandLength_Click()
    RandomApply True, False
End Sub

Private Sub cmdRandAngle_Click()
    RandomApply False, True
End Sub

Private Sub cmdRandBoth_Click()
    RandomApply True, True
End Sub

' ------------------------------------------------------------- match

Private Sub cmdMatch_Click()
    Dim src As Shape, tgts As ShapeRange, t As Shape, sr As ShapeRange, dup As ShapeRange
    Dim i As Long, n As Long
    Set src = FirstTagged(TAG_SRC)
    Set tgts = FindTagged(TAG_TGT)
    If src Is Nothing Or tgts.Count = 0 Then
        MsgBox "Set the source vector and the target vector first.", vbExclamation, "Match Vectors"
        Exit Sub
    End If
    Set sr = SelRange
    ' The vectors themselves are never matched.
    n = sr.IndexOf(src)
    If n > 0 Then sr.Remove n
    For Each t In tgts
        n = sr.IndexOf(t)
        If n > 0 Then sr.Remove n
    Next t
    If sr.Count = 0 Then
        MsgBox "Select the objects to match.", vbExclamation, "Match Vectors"
        Exit Sub
    End If
    ActiveDocument.BeginCommandGroup "Match Vectors"
    If Not chkDuplicate.Value Then
        TransformRange sr, src, tgts(1), chkRotOnly.Value
        If chkDelTarget.Value Then
            If tgts(1).Layer.Editable And Not tgts(1).Locked Then tgts(1).Delete
        End If
    Else
        For Each t In tgts
            Set dup = sr.Duplicate(0, 0)
            TransformRange dup, src, t, chkRotOnly.Value
            If chkDelTarget.Value Then
                If t.Layer.Editable And Not t.Locked Then t.Delete
            End If
        Next t
    End If
    If chkDelSource.Value Then
        If src.Layer.Editable And Not src.Locked Then src.Delete
    End If
    ActiveDocument.EndCommandGroup
    Set SR_Last = sr
    RefreshCounts
End Sub

Private Sub cmdClose_Click()
    Unload Me
End Sub
