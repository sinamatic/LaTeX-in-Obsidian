from PyPDF2 import PdfReader

# Load the PDF to calculate word count
pdf_path = "thesis.pdf"
reader = PdfReader(pdf_path)

# Extract text for pages 1 to 13
text_pages = ""
for page in range(5, 18):  # Pages 5 to 18, Hauptteil ohne Abstract
    text_pages += reader.pages[page].extract_text()

# Calculate the total word count for these pages
word_count = len(text_pages.split())
word_count

# Output the word count
print(word_count)
