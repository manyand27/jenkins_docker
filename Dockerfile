
# Use official Tomcat image
FROM tomcat:10.1

# Copy application HTML file into Tomcat ROOT directory
COPY index.html /usr/local/tomcat/webapps/ROOT/index.html

# Expose Tomcat port
EXPOSE 8080

# Start Tomcat server
CMD ["catalina.sh", "run"]

