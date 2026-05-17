# Use an official lightweight Python runtime as a parent image
FROM python:3.11-slim

# Set system-level environment variables to prevent Python from writing pyc files and buffering stdout
ENV PYTHONDONTWRITEBYTECODE=1
ENV PYTHONUNBUFFERED=1

# Set the working directory inside the container
WORKDIR /app

# Install system dependencies required for building certain Python packages if needed
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Copy only the requirements file first to leverage Docker caching layers efficiently
COPY requirements.txt .

# Install the Python dependencies specified in requirements.txt
RUN pip install --no-cache-dir -r requirements.txt

# Copy the rest of your local application files into the container's working directory
COPY . .

# Expose the default network port that Streamlit uses
EXPOSE 8501

# Configure Streamlit specific health checks and runtime flags to prevent network routing errors
HEALTHCHECK CMD curl --fail http://localhost:8501/_stcore/health

# Set the default command to execute your interactive Streamlit application
ENTRYPOINT ["streamlit", "run", "app.py", "--server.port=8501", "--server.address=0.0.0.0"]