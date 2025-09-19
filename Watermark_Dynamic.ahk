#Persistent
SetBatchLines, -1
SetTimer, MoveOverlay, 40  ; CUSTOMIZATION: Animation speed (ms) - lower = faster (25fps)

; ========================================
; CUSTOMIZATION: POSITIONS AND MOVEMENT SPEEDS
; ========================================
; Initialize movement variables with random starting positions for 1920x1080
dx1 := 3          ; CUSTOMIZATION: Text speed on X (pixels/frame) - positive = right, negative = left
dy1 := 3          ; CUSTOMIZATION: Text speed on Y (pixels/frame) - positive = down, negative = up
Random, x1, 0, 1720  ; CUSTOMIZATION: Text X position (0-1720 for 1920x1080)
Random, y1, 0, 1030  ; CUSTOMIZATION: Text Y position (0-1030 for 1920x1080)
dx2 := -4         ; CUSTOMIZATION: Image speed on X (pixels/frame)
dy2 := 2          ; CUSTOMIZATION: Image speed on Y (pixels/frame)
Random, x2, 0, 1720  ; CUSTOMIZATION: Image X position (0-1720 for 1920x1080)
Random, y2, 0, 880   ; CUSTOMIZATION: Image Y position (0-880 for 1920x1080)

; ========================================
; CUSTOMIZATION: TEXT WATERMARK
; ========================================
; === TEXT WATERMARK ===
Gui, 1: -Caption +AlwaysOnTop +ToolWindow -Border +E0x80  ; CUSTOMIZATION: Window styles
Gui, 1: Color, Red                                        ; CUSTOMIZATION: Text background color (Red, Blue, Green, Yellow, White, Black, Gray, Lime, Aqua, Fuchsia, Navy, Teal, Silver, Maroon, or hex codes: 000000-FFFFFF)
Gui, 1: Font, s20 cWhite Bold, Arial                     ; CUSTOMIZATION: Text font (s20 = size 20, cWhite = white color, Bold = bold style, Arial = font family)
Gui, 1: Add, Text, vWatermarkText -Border, Telegram: Hex_Code  ; CUSTOMIZATION: Displayed text (change "Telegram: Hex_Code" to your desired text)
Gui, 1: Show, x%x1% y%y1% NoActivate, WatermarkText
WinSet, Transparent, 255, WatermarkText                   ; CUSTOMIZATION: Text transparency (0-255, 0=invisible, 255=opaque)

; ========================================
; CUSTOMIZATION: IMAGE WATERMARK
; ========================================
; === IMAGE WATERMARK ===
Gui, 2: -Caption +AlwaysOnTop +ToolWindow -Border +E0x80  ; CUSTOMIZATION: Window styles
Gui, 2: Add, Picture, vLogo -Border, C:\logo.jpg         ; CUSTOMIZATION: Path to watermark image (change "C:\logo.jpg" to your path)
Gui, 2: Show, x%x2% y%y2% NoActivate, WatermarkImage
WinSet, Transparent, 255, WatermarkImage                  ; CUSTOMIZATION: Image transparency (0-255, 0=invisible, 255=opaque)

; Set click-through after a short delay
SetTimer, SetClickThrough, 100  ; CUSTOMIZATION: Click-through delay (ms) - don't change if working

return

; ========================================
; INTERNAL FUNCTIONS - DO NOT MODIFY
; ========================================
SetClickThrough:
    ; Set click-through for both windows using a different approach
    WinGet, hwnd1, ID, WatermarkText
    WinGet, hwnd2, ID, WatermarkImage

    ; Combine click-through and hide from taskbar
    DllCall("SetWindowLong", "Ptr", hwnd1, "Int", -20, "Int", 0x800A0)  ; WS_EX_LAYERED + WS_EX_TRANSPARENT + WS_EX_TOOLWINDOW
    DllCall("SetWindowLong", "Ptr", hwnd2, "Int", -20, "Int", 0x800A0)  ; WS_EX_LAYERED + WS_EX_TRANSPARENT + WS_EX_TOOLWINDOW
    
    ; Additional taskbar hiding
    DllCall("ShowWindow", "Ptr", hwnd1, "Int", 0)  ; Hide
    DllCall("ShowWindow", "Ptr", hwnd2, "Int", 0)  ; Hide
    DllCall("ShowWindow", "Ptr", hwnd1, "Int", 1)  ; Show
    DllCall("ShowWindow", "Ptr", hwnd2, "Int", 1)  ; Show

    ; Force window update
    DllCall("SetWindowPos", "Ptr", hwnd1, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x1)
    DllCall("SetWindowPos", "Ptr", hwnd2, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x1)

    ; Disable this timer after first run
    SetTimer, SetClickThrough, Off
return

; ========================================
; MAIN MOVEMENT FUNCTION
; ========================================
MoveOverlay:
    ; ==== TEXT WATERMARK MOVEMENT ====
    SysGet, mon, MonitorWorkArea
    x1 += dx1  ; CUSTOMIZATION: Text speed on X (modify dx1)
    y1 += dy1  ; CUSTOMIZATION: Text speed on Y (modify dy1)
    if (x1 > monRight - 200 || x1 < monLeft)  ; CUSTOMIZATION: Text X boundaries (200 = text width)
        dx1 := -dx1
    if (y1 > monBottom - 50 || y1 < monTop)   ; CUSTOMIZATION: Text Y boundaries (50 = text height)
        dy1 := -dy1
    Gui, 1: Show, x%x1% y%y1% NoActivate

    ; ==== IMAGE WATERMARK MOVEMENT ====
    x2 += dx2  ; CUSTOMIZATION: Image speed on X (modify dx2)
    y2 += dy2  ; CUSTOMIZATION: Image speed on Y (modify dy2)
    if (x2 > monRight - 200 || x2 < monLeft)  ; CUSTOMIZATION: Image X boundaries (200 = image width)
        dx2 := -dx2
    if (y2 > monBottom - 200 || y2 < monTop)  ; CUSTOMIZATION: Image Y boundaries (200 = image height)
        dy2 := -dy2
    Gui, 2: Show, x%x2% y%y2% NoActivate

    ; ==== COLLISION DETECTION ====
    ; Check if text and image collide (with some margin)
    textRight := x1 + 200   ; CUSTOMIZATION: Text width for collision detection
    textBottom := y1 + 50   ; CUSTOMIZATION: Text height for collision detection
    imageRight := x2 + 200  ; CUSTOMIZATION: Image width for collision detection
    imageBottom := y2 + 200 ; CUSTOMIZATION: Image height for collision detection
    
    if (x1 < imageRight && textRight > x2 && y1 < imageBottom && textBottom > y2) {
        ; Collision detected - reverse both directions
        dx1 := -dx1
        dy1 := -dy1
        dx2 := -dx2
        dy2 := -dy2
        
        ; Move them apart slightly to prevent sticking
        x1 += dx1 * 2  ; CUSTOMIZATION: Separation distance after collision (2 = double speed)
        y1 += dy1 * 2
        x2 += dx2 * 2
        y2 += dy2 * 2
        
        ; Update positions
        Gui, 1: Show, x%x1% y%y1% NoActivate
        Gui, 2: Show, x%x2% y%y2% NoActivate
    }
return
