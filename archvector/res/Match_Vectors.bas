Attribute VB_Name = "MatchVectors"
Option Explicit

' Match Vectors (ARchVEctor). Scale, rotate and move objects so that one
' vector (a line of two nodes, the source) lies on another (the target).
' The window is frmMatchVectors; Ctrl+M opens and closes it.
'
' Vectors are tagged by the shape's name: "MV Source Vector" and
' "MV Target Vector"; the vectors they replaced keep "MV Old ..." so the
' Find Old buttons can bring them back.

Public Const TAG_SRC As String = "MV Source Vector"
Public Const TAG_TGT As String = "MV Target Vector"
Public Const TAG_OLD_SRC As String = "MV Old Source Vector"
Public Const TAG_OLD_TGT As String = "MV Old Target Vector"
Public Const PI As Double = 3.14159265358979

Public FormOpen As Boolean
Public SR_Last As ShapeRange

Public Sub Toggle_Match_Vectors()
    If FormOpen Then
        Unload frmMatchVectors
    Else
        Start_Match_Vectors
    End If
End Sub

Public Sub Start_Match_Vectors()
    If ActiveDocument Is Nothing Then
        MsgBox "Match Vectors will not run when no document is active.", vbExclamation, "Match Vectors"
    Else
        ActiveDocument.Unit = cdrMillimeter
        frmMatchVectors.Show
    End If
End Sub

' ---------------------------------------------------------------- numbers

Public Function Num(ByVal t As String, ByVal dflt As Double) As Double
    t = Replace(Trim(t), ",", ".")
    If t = "" Then
        Num = dflt
    Else
        Num = Val(t)
    End If
End Function

Public Function Angle2(ByVal dx As Double, ByVal dy As Double) As Double
    Dim a As Double
    If dx = 0 And dy = 0 Then
        Angle2 = 0
        Exit Function
    End If
    If dx = 0 Then
        If dy > 0 Then a = 90 Else a = 270
    Else
        a = Atn(dy / dx) * 180 / PI
        If dx < 0 Then a = a + 180
        If a < 0 Then a = a + 360
    End If
    If a >= 360 Then a = a - 360
    Angle2 = a
End Function

Public Function UnitName() As String
    Select Case ActiveDocument.Unit
        Case cdrMillimeter: UnitName = "mm"
        Case cdrCentimeter: UnitName = "cm"
        Case cdrMeter: UnitName = "m"
        Case cdrInch: UnitName = "in"
        Case cdrPoint: UnitName = "pt"
        Case Else: UnitName = "units"
    End Select
End Function

' ----------------------------------------------------------------- vectors

Public Function IsVector(ByVal s As Shape) As Boolean
    IsVector = False
    If s.Type = cdrCurveShape Then
        If s.Curve.Nodes.Count = 2 Then IsVector = True
    End If
End Function

Public Sub VectorData(ByVal s As Shape, ByRef x0 As Double, ByRef y0 As Double, ByRef length As Double, ByRef angle As Double)
    Dim x1 As Double, y1 As Double
    x0 = s.Curve.Nodes(1).PositionX
    y0 = s.Curve.Nodes(1).PositionY
    x1 = s.Curve.Nodes(2).PositionX
    y1 = s.Curve.Nodes(2).PositionY
    length = Sqr((x1 - x0) * (x1 - x0) + (y1 - y0) * (y1 - y0))
    angle = Angle2(x1 - x0, y1 - y0)
End Sub

Public Sub SetVectorLengthAngle(ByVal s As Shape, ByVal length As Double, ByVal angle As Double)
    Dim x0 As Double, y0 As Double
    x0 = s.Curve.Nodes(1).PositionX
    y0 = s.Curve.Nodes(1).PositionY
    s.Curve.Nodes(2).SetPosition x0 + length * Cos(angle * PI / 180), y0 + length * Sin(angle * PI / 180)
End Sub

Public Sub SetVectorLength(ByVal s As Shape, ByVal length As Double)
    Dim x0 As Double, y0 As Double, l As Double, a As Double
    VectorData s, x0, y0, l, a
    SetVectorLengthAngle s, length, a
End Sub

Public Sub SetVectorAngle(ByVal s As Shape, ByVal angle As Double)
    Dim x0 As Double, y0 As Double, l As Double, a As Double
    VectorData s, x0, y0, l, a
    SetVectorLengthAngle s, l, angle
End Sub

Public Sub ReverseVector(ByVal s As Shape)
    Dim x0 As Double, y0 As Double, x1 As Double, y1 As Double
    x0 = s.Curve.Nodes(1).PositionX
    y0 = s.Curve.Nodes(1).PositionY
    x1 = s.Curve.Nodes(2).PositionX
    y1 = s.Curve.Nodes(2).PositionY
    s.Curve.Nodes(1).SetPosition x1, y1
    s.Curve.Nodes(2).SetPosition x0, y0
End Sub

' -------------------------------------------------------------------- tags

Public Function FindTagged(ByVal tag As String) As ShapeRange
    Dim sr As ShapeRange, s As Shape, found As ShapeRange
    Set found = ActiveDocument.CreateShapeRangeFromArray()
    Set sr = ActivePage.Shapes.FindShapes(tag)
    For Each s In sr
        If s.Name = tag Then found.Add s
    Next s
    Set FindTagged = found
End Function

Public Function CountTagged(ByVal tag As String) As Long
    CountTagged = FindTagged(tag).Count
End Function

Public Sub Retag(ByVal fromTag As String, ByVal toTag As String)
    Dim s As Shape
    For Each s In FindTagged(fromTag)
        s.Name = toTag
    Next s
End Sub

Public Sub ClearTag(ByVal tag As String)
    Dim s As Shape
    For Each s In FindTagged(tag)
        s.Name = ""
    Next s
End Sub

Public Function FirstTagged(ByVal tag As String) As Shape
    Dim sr As ShapeRange
    Set sr = FindTagged(tag)
    If sr.Count > 0 Then
        Set FirstTagged = sr(1)
    Else
        Set FirstTagged = Nothing
    End If
End Function

' ----------------------------------------------------------------- matching

Public Sub TransformRange(sr As ShapeRange, ByVal src As Shape, ByVal tgt As Shape, ByVal rotateOnly As Boolean)
    Dim sx As Double, sy As Double, sl As Double, sa As Double
    Dim tx As Double, ty As Double, tl As Double, ta As Double
    Dim cx As Double, cy As Double, k As Double, th As Double
    Dim vx As Double, vy As Double, nx As Double, ny As Double
    VectorData src, sx, sy, sl, sa
    VectorData tgt, tx, ty, tl, ta
    If sl = 0 Then Exit Sub
    cx = 0   ' scaling and turning share one centre; any works
    cy = 0
    If rotateOnly Then
        ' Rotation only keeps the objects where they are: it turns them
        ' about the start of the source vector.
        cx = sx
        cy = sy
    End If
    th = ta - sa
    k = 1
    If Not rotateOnly Then
        k = tl / sl
        If k <> 1 Then sr.SetSizeEx cx, cy, sr.SizeWidth * k, sr.SizeHeight * k
    End If
    If th <> 0 Then sr.RotateEx th, cx, cy
    If Not rotateOnly Then
        ' Where the source's start went, then onto the target's start.
        vx = sx - cx
        vy = sy - cy
        nx = cx + k * (vx * Cos(th * PI / 180) - vy * Sin(th * PI / 180))
        ny = cy + k * (vx * Sin(th * PI / 180) + vy * Cos(th * PI / 180))
        sr.Move tx - nx, ty - ny
    End If
End Sub

Public Function Rnd2(ByVal lo As Double, ByVal hi As Double) As Double
    Rnd2 = lo + Rnd * (hi - lo)
End Function
