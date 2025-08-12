import { MedusaRequest, MedusaResponse } from "@medusajs/framework/http";
import * as fs from 'fs';
import * as path from 'path';
import { promisify } from 'util';

const readFile = promisify(fs.readFile);
const stat = promisify(fs.stat);

export async function GET(
  req: MedusaRequest,
  res: MedusaResponse
) {
  try {
    const filePath = req.params.path;
    
    if (!filePath || Array.isArray(filePath)) {
      return res.status(400).json({ error: 'Invalid file path' });
    }
    
    // Security: Prevent directory traversal attacks
    const safePath = filePath.replace(/\.\./g, '');
    
    // Look for the file in common locations
    const possiblePaths = [
      path.join(process.cwd(), 'uploads', safePath),
      path.join(process.cwd(), 'static', safePath),
      path.join(process.cwd(), 'public', safePath),
      path.join(process.cwd(), safePath), // Check root directory
    ];
    
    console.log('🔍 Looking for file:', safePath);
    console.log('🔍 Checking paths:', possiblePaths);
    
    let fileStat;
    let actualFilePath;
    
    // Try to find the file in any of the possible locations
    for (const checkPath of possiblePaths) {
      try {
        fileStat = await stat(checkPath);
        if (fileStat.isFile()) {
          actualFilePath = checkPath;
          console.log('✅ Found file at:', actualFilePath);
          break;
        }
      } catch (error) {
        // File doesn't exist at this path, continue searching
        continue;
      }
    }
    
    if (!actualFilePath || !fileStat) {
      console.log('❌ File not found:', safePath);
      return res.status(404).json({ 
        error: 'File not found',
        path: safePath,
        searchedPaths: possiblePaths
      });
    }
    
    // Read the file
    const fileBuffer = await readFile(actualFilePath);
    
    // Determine content type based on file extension
    const ext = path.extname(actualFilePath).toLowerCase();
    let contentType = 'application/octet-stream';
    
    switch (ext) {
      case '.jpg':
      case '.jpeg':
        contentType = 'image/jpeg';
        break;
      case '.png':
        contentType = 'image/png';
        break;
      case '.gif':
        contentType = 'image/gif';
        break;
      case '.webp':
        contentType = 'image/webp';
        break;
      case '.svg':
        contentType = 'image/svg+xml';
        break;
      default:
        contentType = 'application/octet-stream';
    }
    
    console.log(`✅ Serving file: ${actualFilePath} (${fileBuffer.length} bytes, ${contentType})`);
    
    // Set CORS headers first (before content headers)
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Accept, x-publishable-api-key');
    res.setHeader('Access-Control-Allow-Credentials', 'false');
    res.setHeader('Access-Control-Max-Age', '86400');
    
    // Set content headers
    res.setHeader('Content-Type', contentType);
    res.setHeader('Content-Length', fileBuffer.length.toString());
    res.setHeader('Cache-Control', 'public, max-age=3600'); // Cache for 1 hour
    
    return res.status(200).send(fileBuffer);
    
  } catch (error) {
    console.error('🚨 Error serving static file:', error);
    return res.status(500).json({ 
      error: 'Internal server error',
      message: error instanceof Error ? error.message : 'Unknown error'
    });
  }
}

export async function OPTIONS(
  req: MedusaRequest,
  res: MedusaResponse
) {
  res.setHeader("Access-Control-Allow-Origin", "*")
  res.setHeader("Access-Control-Allow-Methods", "GET, OPTIONS")
  res.setHeader("Access-Control-Allow-Headers", "Content-Type, Accept")
  res.setHeader("Access-Control-Max-Age", "86400")
  return res.status(200).end()
}

export const CORS = {
  origin: true,
  credentials: true
}
