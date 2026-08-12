from fastapi import FastAPI, File, UploadFile

app = FastAPI(title="OCR API")

@app.get("/")
async def root():
    return {"message": "Backend server is running correctly."}

@app.post("/upload/")
async def upload_image(file: UploadFile = File(...)):
    file_bytes = await file.read()
    return {
        "filename": file.filename,
        "content_type": file.content_type,
        "file_size_bytes": len(file_bytes),
        "message": "이미지 수신 성공"
    }