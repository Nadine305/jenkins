
FROM python:3.11-slim

WORKDIR /app

# Copy requirements.txt from your project into /app
COPY requirements.txt /app/requirements.txt

# Read requirements.txt and install its libraries
RUN pip install --no-cache-dir -r /app/requirements.txt

# Copy the rest of the application
COPY . .

EXPOSE 5000

CMD ["python", "hello.py"]
