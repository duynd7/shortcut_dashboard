# Shortcut Dashboard

A Flutter Windows desktop application that allows users to create, manage, and run their custom scripts with a single click through an intuitive visual dashboard.

## Features

✨ **Add Custom Scripts**: Support for multiple script types:
- Batch files (`.bat`, `.cmd`)
- PowerShell scripts (`.ps1`)
- Node.js scripts (`.js`)
- Python scripts (`.py`)
- Any other executable files

🎨 **Customizable Buttons**: 
- Choose from 15 different icons
- Select from 12 vibrant colors
- Create visually distinct shortcuts

📁 **Profile Management**: Organize scripts by project or context:
- Create multiple profiles for different projects
- Switch between profiles with one click
- Each profile has its own set of scripts
- Profile name displayed in the app bar

⚙️ **Flexible Configuration**:
- Add command-line arguments
- Set custom working directories
- Auto-detect script types from file extensions

💾 **Persistent Storage**: All your shortcuts are saved locally and persist across app restarts

� **Real-time Log Viewer**: Watch script output in real-time with:
- Live stdout and stderr capture
- Color-coded error messages
- Auto-scroll functionality
- Clear and searchable logs

📤 **Import/Export**: Share your script configurations:
- Export all scripts to JSON file
- Import scripts from JSON file
- Merge or replace existing scripts

�🚀 **One-Click Execution**: Simply click any button to run your script instantly

## Getting Started

### Prerequisites

- Flutter SDK (3.10.4 or higher)
- Windows 10 or higher
- Visual Studio 2022 (for building Windows apps)

### Installation

1. Clone or navigate to the project directory:
   ```bash
   cd c:\study\shortcut_dashboard
   ```

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run -d windows
   ```

## How to Use

### Managing Profiles

**Switch Profile:**
1. Click the **swap icon** (⇄) in the app bar
2. Select a profile from the list
3. Your scripts will switch to that profile's collection

**Create New Profile:**
1. Click the **swap icon** (⇄) → **Manage Profiles**
2. Click **"Create New Profile"**
3. Enter a name (e.g., "Work Projects", "Personal Scripts")
4. Add an optional description
5. Click **Save**

**Edit/Delete Profile:**
- In the Manage Profiles dialog, click edit or delete icons
- Note: The Default profile cannot be deleted

### Adding a Script

1. Make sure you're in the right profile (check the app bar)
2. Click the **"+ Add Script"** floating action button
3. Fill in the script details:
   - **Script Name**: A friendly name for your shortcut
   - **Script Path**: Browse or type the full path to your script
   - **Script Type**: Auto-detected or manually select (BAT, PowerShell, Node.js, Python, etc.)
   - **Arguments** (optional): Add command-line arguments
   - **Working Directory** (optional): Set where the script runs from
4. Choose an **icon** and **color** for easy recognition
5. Click **Save**

### Running a Script

- **Click** any button to execute the script
- A **log viewer window** will open automatically showing:
  - Real-time script output (stdout)
  - Error messages in red (stderr)
  - Process ID and execution status
- Use the auto-scroll toggle to pause/resume automatic scrolling
- Clear logs or close the window at any time

### Exporting & Importing Scripts

**To Export:**
1. Switch to the profile you want to export
2. Click the **upload icon** (📤) in the app bar
3. Choose where to save the JSON file (includes profile name in filename)
4. Share this file with others

**To Import:**
1. Click the **download icon** (📥) in the app bar
2. Select a JSON file exported from this app
3. Choose to **Merge** (add to existing) or **Replace All** scripts

### Managing Scripts

**Edit/Delete:**
- **Long-press** or click the **⋮** menu on any button to:
  - Run the script
  - Edit the script configuration
  - Delete the script

**Reorder Scripts:**
1. Click the **sort icon** (⋯) in the app bar
2. **Drag items** up or down to reorder
3. Or use the **arrow buttons**:
   - ⬆️ Move up one position
   - ⬇️ Move down one position
   - ⤒ Move to top
   - ⤓ Move to bottom
4. Click **Save Order** to apply changes
  - Delete the script

### Use Case Examples

**Profile: "Work Projects"**
- Build Frontend
- Build Backend
- Deploy to Staging
- Run Tests
- Start Development Server

**Profile: "Personal Scripts"**
- Backup Photos
- Clean Temp Files
- Update Applications
- System Maintenance

### Script Examples

**Batch File Example:**
- Name: "Build Project"
- Path: `C:\projects\mybuild.bat`
- Type: BAT

**Node.js Example:**
- Name: "Start Server"
- Path: `C:\servers\app.js`
- Type: NODEJS

**PowerShell Example:**
- Name: "Deploy"
- Path: `C:\scripts\deploy.ps1`
- Type: POWERSHELL
- Arguments: `-Verbose -Environment prod`

## Project Structure

```
lib/
├── main.dart                           # Main app entry and dashboard UI
├── models/
│   ├── script_item.dart               # Script data model
│   └── profile.dart                   # Profile data model
├── services/
│   ├── script_runner.dart             # Script execution logic with log capture
│   ├── script_storage.dart            # Local storage with profile support
│   └── script_import_export.dart      # Import/export functionality
└── widgets/
    ├── add_edit_script_dialog.dart    # Add/Edit dialog UI
    ├── script_log_viewer.dart         # Real-time log viewer
    ├── profile_management_dialog.dart # Profile management UI
    └── reorder_scripts_dialog.dart    # Drag-and-drop reordering UI
```

## Dependencies

- `shared_preferences`: ^2.3.3 - Local data persistence
- `file_picker`: ^8.1.6 - File selection dialog
- `path`: ^1.9.0 - Path manipulation utilities

## Building for Release

To create a release build:

```bash
flutter build windows --release
```

The executable will be located at:
```
build\windows\x64\runner\Release\shortcuts_dashboard.exe
```

## Tips

- Use descriptive names and distinct colors to quickly identify scripts
- Scripts run in a new process, so they won't block the UI
- The working directory defaults to the script's directory if not specified
- You can run the same script multiple times simultaneously

## Troubleshooting

**Script doesn't run:**
- Verify the script path is correct
- Ensure you have permissions to execute the script
- For PowerShell scripts, you may need to adjust execution policy
- Check that required interpreters (node, python) are in your PATH

**File picker not working:**
- Make sure the app has file system access permissions

## License

This project is created for personal and educational use.

## Future Enhancements

- [ ] Script output console viewer
- [ ] Keyboard shortcuts
- [ ] Script categories/folders
- [ ] Search and filter functionality
- [ ] Import/Export configurations
- [ ] Scheduled script execution
- [ ] Script templates
