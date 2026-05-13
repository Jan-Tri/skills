Attribute VB_Name = "ImageAltTextFromCaptions"
Option Explicit

' ============================================================
' AddAltTextFromFigureCaptions
'
' Iterates every inline image and floating picture/drawing in
' the main body of the active document (headers and footers
' are skipped).  For each image it looks at the paragraph
' immediately below it; if that paragraph is either styled
' as "Caption" or its text begins with "Figure", "Fig." or
' "Fig " the text is written into the shape's Alt Text
' (AlternativeText) property.
' ============================================================
Sub AddAltTextFromFigureCaptions()

    Dim doc          As Document
    Dim oILS         As InlineShape
    Dim oShape       As Shape
    Dim captionText  As String
    Dim updatedCount As Long
    Dim i            As Long

    Set doc = ActiveDocument
    updatedCount = 0

    ' ── 1. InlineShapes (images anchored inside the text flow) ──────────
    For i = 1 To doc.InlineShapes.Count

        Set oILS = doc.InlineShapes(i)

        ' Skip anything in a header or footer story
        If IsInHeaderOrFooter(oILS.Range) Then GoTo NextInline

        ' Only process image / picture / drawing types
        If Not IsInlineImageType(oILS.Type) Then GoTo NextInline

        captionText = GetFigureCaption(oILS.Range)
        If captionText <> "" Then
            oILS.AlternativeText = captionText
            updatedCount = updatedCount + 1
        End If

NextInline:
    Next i

    ' ── 2. Floating Shapes (pictures / drawings not in text flow) ───────
    For i = 1 To doc.Shapes.Count

        Set oShape = doc.Shapes(i)

        ' Skip anything anchored inside a header or footer
        If IsInHeaderOrFooter(oShape.Anchor) Then GoTo NextShape

        ' Only process image / picture / drawing types
        If Not IsFloatingImageType(oShape.Type) Then GoTo NextShape

        captionText = GetFigureCaption(oShape.Anchor)
        If captionText <> "" Then
            oShape.AlternativeText = captionText
            updatedCount = updatedCount + 1
        End If

NextShape:
    Next i

    MsgBox "Done!  Alt text updated for " & updatedCount & " image(s).", _
           vbInformation, "Add Alt Text from Captions"

End Sub


' ── Helper: detect header / footer story types ──────────────────────────
Private Function IsInHeaderOrFooter(rng As Range) As Boolean
    Select Case rng.StoryType
        Case wdPrimaryHeaderStory, wdPrimaryFooterStory, _
             wdFirstPageHeaderStory, wdFirstPageFooterStory, _
             wdEvenPagesHeaderStory, wdEvenPagesFooterStory
            IsInHeaderOrFooter = True
        Case Else
            IsInHeaderOrFooter = False
    End Select
End Function


' ── Helper: inline shape types that represent images / drawings ──────────
Private Function IsInlineImageType(shapeType As WdInlineShapeType) As Boolean
    Select Case shapeType
        Case wdInlineShapePicture, _
             wdInlineShapeLinkedPicture, _
             wdInlineShapeEmbeddedOLEObject, _
             wdInlineShapeLinkedOLEObject, _
             wdInlineShapeOLEControlObject
            IsInlineImageType = True
        Case Else
            IsInlineImageType = False
    End Select
End Function


' ── Helper: floating shape types that represent images / drawings ────────
Private Function IsFloatingImageType(shapeType As MsoShapeType) As Boolean
    Select Case shapeType
        Case msoPicture, _
             msoLinkedPicture, _
             msoEmbeddedOLEObject, _
             msoLinkedOLEObject, _
             msoCanvas, _
             msoSmartArt, _
             msoGroup
            IsFloatingImageType = True
        Case Else
            IsFloatingImageType = False
    End Select
End Function


' ── Core: return the figure caption text from the paragraph below ────────
'
' Looks at the paragraph immediately following the paragraph that
' contains (or anchors) the image.  Returns the paragraph text if it
' qualifies as a figure caption; otherwise returns "".
'
' A paragraph qualifies as a figure caption when EITHER:
'   (a) its style name contains the word "caption" (case-insensitive), OR
'   (b) its text starts with "Figure", "Fig." or "Fig " (case-insensitive)
'
Private Function GetFigureCaption(rng As Range) As String

    Dim currentPara As Paragraph
    Dim nextPara    As Paragraph
    Dim rawText     As String
    Dim cleanText   As String
    Dim lowerText   As String

    GetFigureCaption = ""

    ' Paragraph that holds the image (or its anchor)
    Set currentPara = rng.Paragraphs(1)
    If currentPara Is Nothing Then Exit Function

    ' The paragraph immediately below the image
    Set nextPara = currentPara.Next
    If nextPara Is Nothing Then Exit Function

    ' Strip the trailing paragraph mark (Chr(13) or Chr(7))
    rawText   = nextPara.Range.Text
    cleanText = Trim(Left(rawText, Len(rawText) - 1))
    lowerText = LCase(cleanText)

    If cleanText = "" Then Exit Function

    ' ── Check 1: Word's built-in or custom Caption paragraph style ───────
    If InStr(1, LCase(nextPara.Style.NameLocal), "caption") > 0 Then
        GetFigureCaption = cleanText
        Exit Function
    End If

    ' ── Check 2: Text that begins with a figure label ────────────────────
    If InStr(1, lowerText, "figure") = 1 Or _
       InStr(1, lowerText, "fig.") = 1  Or _
       InStr(1, lowerText, "fig ")  = 1 Then
        GetFigureCaption = cleanText
    End If

End Function
