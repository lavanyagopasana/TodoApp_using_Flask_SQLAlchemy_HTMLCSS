# Use lightweight Python   , importing official python image
FROM python:3.11-slim

# Set working directory
WORKDIR /app

# Install system dependencies for libsass
RUN apt-get update && apt-get install -y build-essential libsass1 && rm -rf /var/lib/apt/lists/*

# Copy dependencies first
COPY requirements.txt .

# Install Python deps
RUN pip install --no-cache-dir -r requirements.txt

# Copy project files
COPY . .

# Expose Flask port
EXPOSE 5000

# Run app with Gunicorn
# CMD ["gunicorn", "-b", "0.0.0.0:5000", "app:app"]

# to deploy with docker image on render
CMD ["sh", "-c", "gunicorn -b 0.0.0.0:$PORT app:app"]


#          **************************************************************************************************************************


# to create a virtual environment ->
#  python -m venv venv  

# to activate virtual environment ->
# venv\Scripts\activate    

# to build a docker image ->
# docker build -t flask-task-manager .

# to deactivate venv ->
# deactivate

# to create a requirements.txt ->
# pip freeze > requirements.txt


# A Procfile is a text file used by platforms like Heroku, Railway, or other PaaS (Platform-as-a-Service) providers to tell the server how to run your application.
# It doesn’t have an extension—just Procfile.
# It defines process types and the commands to run them.  
#Procfile tells the server how to start your app.

# web: gunicorn app:app means: “Start a web server using Gunicorn to run the Flask app in app.py.”  ->

# to install gunicorn ->
# pip install gunicorn

#Procfile tells the server how to start your app, "web: gunicorn app:app" means: “Start a web server using Gunicorn to run the Flask app in app.py.” ->
# web: gunicorn app:app

# to create a Procfile with the content - "web: gunicorn app:app" ->
# echo web: gunicorn app:app > Procfile

# cat command is used  to read the contents of a file and display it on the terminal. ->
# cat Procfile





# Observations about your code

# SQLite → You’re using sqlite:///database.db, so this app can run in a single container (no need for Docker Compose yet).
# Flask-Assets + libsass → We must install libsass in requirements.txt.
# App entry point → Your file is named app.py and Flask object is app, so Gunicorn should run it as app:app.
# Database initialization → db.create_all() inside if __name__ == "__main__": is fine, but with Gunicorn it won’t run (since that block won’t execute).
# Fix: Move db.create_all() into app startup (before first request).

# 🔹 Step 1: Update requirements.txt

# Make sure you have:

# flask
# flask_sqlalchemy
# flask_assets
# libsass
# gunicorn

# 🔹 Step 2: Small Fix in app.py

# Move database creation outside the if __name__ == "__main__": block, so Gunicorn will also create it:

# @app.before_first_request
# def create_tables():
#     db.create_all()

# Then remove with app.app_context(): db.create_all() from the bottom.



# 🔹 Step 3: Create Dockerfile

# In your project root, add:

# # Use lightweight Python
# FROM python:3.11-slim

# # Set working directory
# WORKDIR /app

# # Install system dependencies for libsass
# RUN apt-get update && apt-get install -y build-essential libsass1 && rm -rf /var/lib/apt/lists/*

# # Copy dependencies first
# COPY requirements.txt .

# # Install Python deps
# RUN pip install --no-cache-dir -r requirements.txt

# # Copy project files
# COPY . .

# # Expose Flask port
# EXPOSE 5000

# # Run app with Gunicorn
# CMD ["gunicorn", "-b", "0.0.0.0:5000", "app:app"]



# 🔹 Step 4: Build & Run
# docker build -t flask-task-manager .
# docker run -d -p 5000:5000 flask-task-manager


# Open: 👉 http://localhost:5000

# to Check if the container is still running ->
# docker ps


# to stop the container 
# docker stop 024b8a7fa37a(id)


# 🔹 5.    ****************************   Share the link  *******************************


# 🔹 Option 1: Share via Docker Hub (most common)

# Create a Docker Hub account
# 👉 https://hub.docker.com

# Tag your image (with your Docker Hub username) ->
# Example:
# docker tag flask-task-manager yourusername/flask-task-manager:latest


# Login to Docker Hub ->
# docker login


# Push your image ->
# docker push yourusername/flask-task-manager:latest


# Share with others ->
# They can now run:

# docker pull yourusername/flask-task-manager:latest
# docker run -p 5000:5000 yourusername/flask-task-manager:latest


# ✅ Works anywhere — no code setup needed.

# 🔹 Option 2: Share as a .tar file (offline)

# Save your image to a tar file:   ->
# docker save -o flask-task-manager.tar flask-task-manager


# Send the .tar file to your friend (USB, email, Google Drive, etc.).

# They load the image on their computer: ->
# docker load -i flask-task-manager.tar


# Run it ->
# docker run -p 5000:5000 flask-task-manager


# 🔹 Option 3: Share source + Dockerfile (developer-friendly)

# Zip your project folder (app.py, templates/, static/, Dockerfile, requirements.txt).

# Share it.

# They build it themselves: ->

# docker build -t flask-task-manager .
# docker run -p 5000:5000 flask-task-manager