from PIL import Image, ImageDraw, ImageFont
import os

def create_icon(output_path, size=1024):
    # Create a new image with a white background
    img = Image.new('RGBA', (size, size), (255, 0, 0, 0))
    d = ImageDraw.Draw(img)
    
    # Draw a rounded rectangle
    margin = size // 10
    d.rounded_rectangle(
        [(margin, margin), (size - margin, size - margin)],
        radius=size//5,
        fill=(0, 120, 215, 255)  # Blue color
    )
    
    # Add text
    try:
        # Try to use Arial, fall back to default if not available
        font_size = size // 3
        try:
            font = ImageFont.truetype("Arial", font_size)
        except:
            font = ImageFont.load_default()
            
        text = "ET"
        text_bbox = d.textbbox((0, 0), text, font=font)
        text_width = text_bbox[2] - text_bbox[0]
        text_height = text_bbox[3] - text_bbox[1]
        
        position = ((size - text_width) // 2, (size - text_height) // 2 - size//20)
        d.text(position, text, font=font, fill=(255, 255, 255, 255))
    except Exception as e:
        print(f"Error adding text: {e}")
    
    # Save the image
    img.save(output_path, 'PNG')
    print(f"Icon created at {output_path}")

if __name__ == "__main__":
    # Create directory if it doesn't exist
    os.makedirs('icons', exist_ok=True)
    
    # Create different icon sizes
    sizes = [16, 32, 64, 128, 256, 512, 1024]
    for size in sizes:
        create_icon(f'icons/icon_{size}.png', size)
    
    print("Icons created successfully!")
