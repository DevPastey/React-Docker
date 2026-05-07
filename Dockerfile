FROM  node:20-alpine

# Create a user with permissions to run the app
# -S -> Create a system user (no home directory, no password)  
# -G -> Add the user to the specified group
#This is a good practice for security, as it prevents the app from running with root privileges inside the container.
# If the app is run as root, any security vulnerability in the app could potentially allow an attacker to gain control of the entire container, which could lead to further attacks on the host system. By creating a non-root user and running the app with that user's permissions, you limit the potential damage that could be caused by a security breach in the app.  
# It is a good practice to run the app as a non-root user inside the container to enhance security. 
RUN addgroup app && adduser -S -G app app

# set the user to run the app
USER app

# set the working directory inside the container
WORKDIR /app

# copy package.json and package-lock.json to the working directory
# this is done before copying the rest of the app's source code to take advantage of Docker's caching mechanism.
# If the package.json files haven't changed, Docker can use the cached layer for the npm install step, which can speed up the build process. If we copied the entire source code before running npm install, any change in the source code would invalidate the cache for the npm install step, even if the dependencies haven't changed, leading to longer build times.
COPY package*.json ./

# sometimes the ownership of the files in the working directory is changed to root
# and thus the app can't access the files and throws an error -> EACCES: permission denied
# to avoid this, change the ownership of the files to the root user
USER root

# change the ownership of the /app directory to the app user
# chown -R <user>:<group> <directory>
# chown command changes the user and/or group ownership of a file or directory.
RUN chown -R app:app .

# change the user back to the app user
USER app

# install the dependencies
RUN npm install

# copy the rest of the app's source code to the working directory
COPY . .

# expose the port that the app will run on
EXPOSE 5173

# set the command to run the app when the container starts
CMD ["npm", "run", "dev"]