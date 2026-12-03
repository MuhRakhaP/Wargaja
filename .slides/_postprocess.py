from pptx import Presentation
from pptx.util import Inches
from PIL import Image
import os
import sys

ppt = sys.argv[1]
img = sys.argv[2]
prs = Presentation(ppt)

# Slide 5 (index 4): place the app preview inside its framed panel WITHOUT
# distorting it. The panel region is x 56%-94% y 24%-69% on a 13.333x7.5 deck.
slide = prs.slides[4]
if os.path.exists(img):
    box_left = 13.333 * 0.56
    box_top = 7.5 * 0.30
    box_w = 13.333 * (0.94 - 0.56)
    box_h = 7.5 * (0.75 - 0.30)
    img_w, img_h = Image.open(img).size
    scale = min(box_w / img_w, box_h / img_h)
    pic_w = img_w * scale
    pic_h = img_h * scale
    left = box_left + (box_w - pic_w) / 2
    top = box_top + (box_h - pic_h) / 2
    pic = slide.shapes.add_picture(img, Inches(left), Inches(top),
                                   width=Inches(pic_w), height=Inches(pic_h))
    try:
        pic.name = 'slides-visual:wargaja-mockup'
    except Exception:
        pass

# Make every text run explicit: Segoe UI for text frames AND native table cells.
for slide in prs.slides:
    for shape in slide.shapes:
        if shape.has_text_frame:
            for para in shape.text_frame.paragraphs:
                for run in para.runs:
                    if run.font.name is None:
                        run.font.name = 'Segoe UI'
        if getattr(shape, 'has_table', False):
            for row in shape.table.rows:
                for cell in row.cells:
                    for para in cell.text_frame.paragraphs:
                        for run in para.runs:
                            if run.font.name is None:
                                run.font.name = 'Segoe UI'

prs.save(ppt)
print('ok')
