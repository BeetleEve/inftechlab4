FROM python:3.10
COPY text_tool.py /app/
WORKDIR /app
CMD ["python"]
