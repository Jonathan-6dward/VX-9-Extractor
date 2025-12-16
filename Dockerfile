# Use an official Python runtime as a parent image
FROM python:3.11-slim

# Install system dependencies required for tkinter and Tesseract OCR
RUN apt-get update && apt-get install -y \
    tk \
    tesseract-ocr \
    tesseract-ocr-por \
    --no-install-recommends && \
    rm -rf /var/lib/apt/lists/*

# Set the working directory in the container
WORKDIR /app

# Copy the requirements file and install Python dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy the application script
COPY carousel_text_extractor.py .

# Set the command to run the application
CMD ["python3", "carousel_text_extractor.py"]