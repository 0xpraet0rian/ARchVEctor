Attribute VB_Name = "MatchVectors"
Option Explicit

' Match Vectors (ARchVEctor): scale, rotate and move objects so that one
' vector (a line of two nodes, the source) lies on another (the target).
'
'  1. Select a line of two nodes and run MatchSelection: it becomes the
'     SOURCE vector. Do the same with a second line: the TARGET vector.
'  2. Select the objects (not the lines) and run MatchSelection: they are
'     scaled by target length / source length, turned by the difference
'     of the angles and moved so that the source's start lies on the
'     target's start.
'  MatchRotateOnly only turns the objects by the difference of the angles.
'  ClearVectors forgets both vectors.

Private Const SRC_NAME As String = "MV Source Vector"
Private Const TGT_NAME As String = "MV Target Vector"
Private Const PI As Double = 3.14159265358979

Private Function Angle2(ByVal dx As Double, ByVal dy As Double) As Double
    If dx > 0 Then
        Angle2 = Atn(dy / dx) * 180 / PI
    ElseIf dx < 0 Then
        If dy >= 0 Then
            Angle2 = Atn(dy / dx) * 180 / PI + 180
        Else
            Angle2 = Atn(dy / dx) * 180 / PI - 180
        End If
    Else
        If dy > 0 Then
            Angle2 = 90
        ElseIf dy < 0 Then
            Angle2 = -90
        Else
            Angle2 = 0
        End If
    End If
End Function

Private Function IsVector(ByVal s As Shape) As Boolean
    IsVector = False
    If s.Type = cdrCurveShape Then
        If s.Curve.Nodes.Count = 2 Then IsVector = True
    End If
End Function

Private Function FindVector(ByVal nm As String) As Shape
    Dim s As Shape
    Set FindVector = Nothing
    For Each s In ActivePage.Shapes
        If s.Name = nm Then
            Set FindVector = s
            Exit Function
        End If
    Next s
End Function

Private Sub VectorData(ByVal s As Shape, ByRef x0 As Double, ByRef y0 As Double, ByRef length As Double, ByRef angle As Double)
    Dim x1 As Double, y1 As Double
    x0 = s.Curve.Nodes(1).PositionX
    y0 = s.Curve.Nodes(1).PositionY
    x1 = s.Curve.Nodes(2).PositionX
    y1 = s.Curve.Nodes(2).PositionY
    length = Sqr((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0))
    angle = Angle2(x1 - x0, y1 - y0)
End Sub

Private Sub Mark(ByVal s As Shape, ByVal nm As String)
    Dim old As Shape
    Set old = FindVector(nm)
    Do While Not old Is Nothing
        old.Name = ""
        Set old = FindVector(nm)
    Loop
    s.Name = nm
End Sub

Public Sub MarkSource()
    If ActiveSelection.Shapes.Count = 1 Then
        If IsVector(ActiveSelection.Shapes(1)) Then
            Mark ActiveSelection.Shapes(1), SRC_NAME
            MsgBox "Source vector set.", vbInformation, "Match Vectors"
            Exit Sub
        End If
    End If
    MsgBox "Select one line of two nodes.", vbExclamation, "Match Vectors"
End Sub

Public Sub MarkTarget()
    If ActiveSelection.Shapes.Count = 1 Then
        If IsVector(ActiveSelection.Shapes(1)) Then
            Mark ActiveSelection.Shapes(1), TGT_NAME
            MsgBox "Target vector set.", vbInformation, "Match Vectors"
            Exit Sub
        End If
    End If
    MsgBox "Select one line of two nodes.", vbExclamation, "Match Vectors"
End Sub

Public Sub ClearVectors()
    Dim s As Shape
    Set s = FindVector(SRC_NAME)
    If Not s Is Nothing Then s.Name = ""
    Set s = FindVector(TGT_NAME)
    If Not s Is Nothing Then s.Name = ""
End Sub

Private Sub Apply(ByVal rotateOnly As Boolean)
    Dim src As Shape, tgt As Shape, sr As ShapeRange
    Dim sx As Double, sy As Double, sl As Double, sa As Double
    Dim tx As Double, ty As Double, tl As Double, ta As Double
    Dim cx As Double, cy As Double, k As Double, th As Double
    Dim vx As Double, vy As Double, nx As Double, ny As Double

    Set src = FindVector(SRC_NAME)
    Set tgt = FindVector(TGT_NAME)
    If src Is Nothing Or tgt Is Nothing Then
        MsgBox "Set the source and the target vector first (select a line of two nodes and run Match Vectors).", vbExclamation, "Match Vectors"
        Exit Sub
    End If
    Set sr = ActiveSelectionRange
    If sr.Count = 0 Then
        MsgBox "Select the objects to match.", vbExclamation, "Match Vectors"
        Exit Sub
    End If

    VectorData src, sx, sy, sl, sa
    VectorData tgt, tx, ty, tl, ta
    If sl = 0 Then
        MsgBox "The source vector has no length.", vbExclamation, "Match Vectors"
        Exit Sub
    End If

    cx = sr.RotationCenterX
    cy = sr.RotationCenterY
    th = ta - sa
    k = 1
    If Not rotateOnly Then
        k = tl / sl
        sr.SetSizeEx cx, cy, sr.SizeWidth * k, sr.SizeHeight * k
    End If
    sr.RotateEx th, cx, cy
    If Not rotateOnly Then
        ' Where the source's start went, then to the target's start.
        vx = sx - cx
        vy = sy - cy
        nx = cx + k * (vx * Cos(th * PI / 180) - vy * Sin(th * PI / 180))
        ny = cy + k * (vx * Sin(th * PI / 180) + vy * Cos(th * PI / 180))
        sr.Move tx - nx, ty - ny
    End If
End Sub

Public Sub MatchRotateOnly()
    Apply True
End Sub

' One key for all of it: one line selected sets the source, then the
' target; anything else is matched.
Public Sub MatchSelection()
    Dim s As Shape
    If ActiveSelection.Shapes.Count = 1 Then
        Set s = ActiveSelection.Shapes(1)
        If IsVector(s) Then
            If FindVector(SRC_NAME) Is Nothing Then
                Mark s, SRC_NAME
                MsgBox "Source vector set. Select a second line for the target.", vbInformation, "Match Vectors"
            Else
                Mark s, TGT_NAME
                MsgBox "Target vector set. Select the objects and run Match Vectors.", vbInformation, "Match Vectors"
            End If
            Exit Sub
        End If
    End If
    Apply False
End Sub
