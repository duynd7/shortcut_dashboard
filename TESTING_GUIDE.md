# Testing the New Features

## 1. Testing the Log Viewer

### Using the included test script:
1. In the running app, click **"+ Add Script"**
2. Fill in the details:
   - Name: **Test Script**
   - Click **Browse** and select `test_script.bat` (in the project root)
   - Type should auto-detect as **BAT**
   - Choose any icon and color
3. Click **Save**
4. Click the **Test Script** button
5. **Log viewer window will open** showing:
   - Real-time output from the script
   - Progress messages
   - System information

### Watch for these features:
- ✅ Output appears line by line (real-time)
- ✅ Auto-scroll keeps you at the bottom
- ✅ Pause icon (⏸) to disable auto-scroll
- ✅ Delete icon to clear logs
- ✅ Log count shown at top
- ✅ Green text for normal output, red for errors

## 2. Testing Export Functionality

1. Click the **upload icon** (📤) in the top-right corner
2. Choose where to save the file (default name includes timestamp)
3. Click **Save**
4. Success message will appear
5. Check the saved JSON file - it contains all your script configurations

### JSON Format:
```json
{
  "version": "1.0",
  "exportDate": "2026-01-02T...",
  "scripts": [
    {
      "id": "...",
      "name": "Test Script",
      "scriptPath": "C:\\...",
      ...
    }
  ]
}
```

## 3. Testing Import Functionality

### Option A: Merge Scripts
1. Click the **download icon** (📥) in the top-right
2. Select a previously exported JSON file
3. Choose **"Merge"** button
4. Imported scripts are added to your existing ones
5. Success message shows how many were added

### Option B: Replace All
1. Click the **download icon** (📥)
2. Select a JSON file
3. Choose **"Replace All"** button
4. All existing scripts are removed
5. Only imported scripts remain

## 4. Testing with Different Script Types

### PowerShell Script Example:
Create `test.ps1`:
```powershell
Write-Host "Starting PowerShell script..."
1..5 | ForEach-Object {
    Write-Host "Step $_/5"
    Start-Sleep -Seconds 1
}
Write-Host "Complete!"
```

### Node.js Script Example:
Create `test.js`:
```javascript
console.log("Starting Node.js script...");
for (let i = 1; i <= 5; i++) {
    console.log(`Step ${i}/5`);
}
console.log("Complete!");
```

## 5. Sharing Scripts with Others

### To share your collection:
1. **Export** all scripts to a JSON file
2. Send the JSON file to someone
3. They can **Import** it into their Shortcuts Dashboard
4. They'll see all your script configurations (but not the actual script files!)

### Important Note:
- The JSON file only contains **configurations** (names, paths, icons, colors)
- The actual script files (.bat, .ps1, .js, etc.) are **NOT** included
- Recipients need to have the scripts at the same paths, or edit the paths after importing

## Known Behaviors

- Scripts run in background processes
- Log viewer captures stdout and stderr
- You can run multiple scripts simultaneously
- Each script opens its own log viewer
- Closing the log viewer doesn't stop the script
- Scripts persist in local storage automatically
- Export format is human-readable JSON

## Tips

- Use meaningful names for easy identification
- Add the test script first to verify everything works
- Export your configuration regularly as a backup
- The log viewer helps debug script issues
- Error messages appear in red for quick identification
