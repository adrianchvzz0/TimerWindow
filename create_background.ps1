$bmp = New-Object System.Drawing.Bitmap 600, 400
$graphics = [System.Drawing.Graphics]::FromImage($bmp)
$graphics.Clear([System.Drawing.Color]::LightGray)
$font = New-Object System.Drawing.Font('Arial', 24, [System.Drawing.FontStyle]::Bold)
$brush = [System.Drawing.Brushes]::Black
$rect = New-Object System.Drawing.RectangleF(20, 150, 560, 100)
$format = New-Object System.Drawing.StringFormat
$format.Alignment = [System.Drawing.StringAlignment]::Center
$graphics.DrawString("Arrastre a la carpeta de Aplicaciones", $font, $brush, $rect, $format)
$bmp.Save("$PWD/dist/.background/background.png", [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bmp.Dispose()
