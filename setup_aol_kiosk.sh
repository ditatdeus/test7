#!/bin/bash

# -----------------------------------------------------------------------------
# AOL KIOSK TRANSFORMER - Ubuntu 24.04 LTS
# Role: System Architect & Frontend Developer
# -----------------------------------------------------------------------------

set -e

# 1. PRE-FLIGHT CHECKS
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root."
  exit
fi

KIOSK_USER="aoluser"
INTERFACE_DIR="/home/$KIOSK_USER/interface"

echo ">>> Starting AOL Kiosk Transformation..."
echo ">>> Updating Repositories..."
apt-get update

# 2. INSTALL SYSTEM DEPENDENCIES
# Xorg: Display Server
# Openbox: Window Manager
# LightDM: Login Manager
# Chromium: The 'Engine' for our UI
# Plymouth: Boot splash
echo ">>> Installing Xorg, Openbox, LightDM, and Chromium..."
DEBIAN_FRONTEND=noninteractive apt-get install -y \
    xserver-xorg \
    x11-xserver-utils \
    openbox \
    lightdm \
    chromium-browser \
    plymouth \
    plymouth-themes \
    fonts-verdana \
    unzip

# 3. USER CONFIGURATION
echo ">>> Creating Kiosk User: $KIOSK_USER..."
if id "$KIOSK_USER" &>/dev/null; then
    echo "User exists, skipping creation."
else
    useradd -m -s /bin/bash $KIOSK_USER
    # Set a temporary password just in case, though we use autologin
    echo "$KIOSK_USER:Welcome123!" | chpasswd
fi

mkdir -p $INTERFACE_DIR

# 4. FRONTEND GENERATION (HTML/CSS)
# Recreating AOL 6.0 / Win9x aesthetic using CSS borders/shadows
echo ">>> Generating AOL 6.0 HTML Assets..."

cat <<EOF > $INTERFACE_DIR/style.css
:root {
    --win-gray: #c0c0c0;
    --win-dark: #808080;
    --win-light: #ffffff;
    --win-black: #000000;
    --title-blue: #000080;
}

body {
    margin: 0;
    padding: 0;
    background-color: #006699; /* AOL Background Blue */
    font-family: "Verdana", "Arial", sans-serif;
    overflow: hidden;
    cursor: default;
}

/* UTILS: Windows 9x Bevels */
.outset {
    border-top: 2px solid var(--win-light);
    border-left: 2px solid var(--win-light);
    border-right: 2px solid var(--win-dark);
    border-bottom: 2px solid var(--win-dark);
    background-color: var(--win-gray);
}

.inset {
    border-top: 2px solid var(--win-dark);
    border-left: 2px solid var(--win-dark);
    border-right: 2px solid var(--win-light);
    border-bottom: 2px solid var(--win-light);
    background-color: #fff;
}

/* TOP MENU BAR */
#app-bar {
    width: 100vw;
    height: 24px;
    display: flex;
    align-items: center;
    padding-left: 5px;
    box-sizing: border-box;
}

.menu-item {
    padding: 2px 8px;
    font-size: 11px;
}

/* NAVIGATION RIBBON */
#nav-ribbon {
    width: 100vw;
    height: 80px;
    display: flex;
    align-items: center;
    justify-content: flex-start;
    padding: 0 10px;
    box-sizing: border-box;
    gap: 5px;
}

.nav-btn-container {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    width: 60px;
    cursor: pointer;
}

.nav-icon {
    font-size: 30px;
    margin-bottom: 2px;
    text-shadow: 1px 1px 0px #fff;
}

.nav-text {
    font-size: 10px;
    font-weight: bold;
    color: #000;
}

.spinner-logo {
    width: 50px;
    height: 50px;
    background: white;
    border-radius: 50%;
    border: 4px solid var(--title-blue);
    display: flex;
    align-items: center;
    justify-content: center;
    font-weight: bold;
    color: var(--title-blue);
    margin-right: 20px;
    box-shadow: 2px 2px 5px rgba(0,0,0,0.3);
    animation: spin 10s linear infinite;
}
@keyframes spin { 100% { transform: rotate(360deg); } }

/* WINDOWS MDI AREA */
#desktop-area {
    position: relative;
    width: 100%;
    height: calc(100vh - 104px);
}

.window {
    position: absolute;
    display: flex;
    flex-direction: column;
    box-shadow: 4px 4px 0px rgba(0,0,0,0.2);
}

.title-bar {
    background: linear-gradient(90deg, var(--title-blue), #1084d0);
    color: white;
    padding: 2px 4px;
    font-weight: bold;
    font-size: 12px;
    display: flex;
    justify-content: space-between;
    align-items: center;
}

.window-controls span {
    background: var(--win-gray);
    color: black;
    font-size: 10px;
    padding: 0 4px;
    margin-left: 2px;
    border: 1px outset #fff;
    cursor: pointer;
}

.window-content {
    flex-grow: 1;
    padding: 10px;
    overflow: auto;
}

/* WELCOME WINDOW SPECIFICS */
#welcome-win {
    top: 50px;
    left: 50px;
    width: 500px;
    height: 350px;
}

.welcome-grid {
    display: grid;
    grid-template-columns: 150px 1fr;
    height: 100%;
    gap: 10px;
}

.mailbox-btn {
    background: var(--win-gray);
    border: 2px outset #fff;
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    padding: 10px;
    cursor: pointer;
}
.mailbox-btn:active { border-style: inset; }

.big-icon { font-size: 50px; color: goldenrod; }

.welcome-msg {
    font-size: 24px;
    font-family: "Times New Roman", serif;
    font-style: italic;
    color: var(--title-blue);
}

/* BUDDY LIST SPECIFICS */
#buddy-win {
    top: 20px;
    right: 20px;
    width: 200px;
    height: 400px;
}

.buddy-tree {
    background: white;
    height: 100%;
    width: 100%;
    padding: 5px;
    box-sizing: border-box;
    font-size: 11px;
}
.group { font-weight: bold; margin-top: 5px; }
.buddy { padding-left: 15px; color: black; }
.buddy.online { color: blue; }
EOF

cat <<EOF > $INTERFACE_DIR/index.html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>AOL 6.0</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

    <div id="app-bar" class="outset">
        <div class="menu-item">File</div>
        <div class="menu-item">Edit</div>
        <div class="menu-item">Window</div>
        <div class="menu-item">Sign Off</div>
        <div class="menu-item">Help</div>
    </div>

    <div id="nav-ribbon" class="outset">
        <div class="spinner-logo" class="inset">AOL</div>
        
        <div class="nav-btn-container">
            <div class="nav-icon">📧</div>
            <div class="nav-text">Read</div>
        </div>
        <div class="nav-btn-container">
            <div class="nav-icon">📝</div>
            <div class="nav-text">Write</div>
        </div>
        <div class="nav-btn-container">
            <div class="nav-icon">📬</div>
            <div class="nav-text">Mail</div>
        </div>
        <div class="nav-btn-container">
            <div class="nav-icon">👥</div>
            <div class="nav-text">Center</div>
        </div>
         <div class="nav-btn-container">
            <div class="nav-icon">☁️</div>
            <div class="nav-text">Internet</div>
        </div>
    </div>

    <div id="desktop-area">
        
        <div id="welcome-win" class="window outset">
            <div class="title-bar">
                <span>Welcome, AolUser!</span>
                <div class="window-controls"><span>_</span><span>X</span></div>
            </div>
            <div class="window-content">
                <div class="welcome-grid">
                    <div class="left-col">
                        <div class="mailbox-btn">
                            <div class="big-icon">📫</div>
                            <div style="font-weight:bold; margin-top:5px; color:#000080;">YOU HAVE MAIL</div>
                        </div>
                        <br>
                        <div class="mailbox-btn">
                            <div>🖼️</div>
                            <div style="font-size:10px;">AOL Channels</div>
                        </div>
                    </div>
                    <div class="right-col">
                        <div class="welcome-msg">Welcome, AolUser!</div>
                        <p style="font-size:11px;">
                            <br>
                            <b>AOL News:</b><br>
                            Top stories for today...<br><br>
                            <b>Weather:</b><br>
                            72°F - Sunny
                        </p>
                    </div>
                </div>
            </div>
        </div>

        <div id="buddy-win" class="window outset">
            <div class="title-bar">
                <span>Buddy List</span>
                <div class="window-controls"><span>_</span><span>X</span></div>
            </div>
            <div class="window-content inset">
                <div class="buddy-tree">
                    <div class="group">Buddies (2/15)</div>
                    <div class="buddy online">CoolGuy99</div>
                    <div class="buddy online">NetSurfer</div>
                    <div class="group">Family (0/4)</div>
                    <div class="group">Co-Workers (0/10)</div>
                </div>
            </div>
        </div>

    </div>

</body>
</html>
EOF

# Fix permissions
chown -R $KIOSK_USER:$KIOSK_USER $INTERFACE_DIR

# 5. CONFIGURE OPENBOX AUTOSTART
# We need to disable screen blanking and launch Chromium
echo ">>> Configuring Openbox Autostart..."
mkdir -p /home/$KIOSK_USER/.config/openbox

cat <<EOF > /home/$KIOSK_USER/.config/openbox/autostart
# Disable screen saver/power management
xset s off
xset s noblank
xset -dpms

# Launch Chromium in Kiosk Mode
# --kiosk: Fullscreen, no chrome
# --no-first-run: Skip 'Welcome to Chromium'
# --incognito: No caching session data
# --disable-translate: No 'Translate this page' bar
chromium-browser \
  --kiosk \
  --no-first-run \
  --incognito \
  --disable-infobars \
  --disable-session-crashed-bubble \
  --disable-translate \
  --noerrdialogs \
  "file://$INTERFACE_DIR/index.html" &
EOF

# Configure Openbox RC to remove borders (redundancy for kiosk mode)
# Using sed to modify the default rc.xml if it exists, or creating minimal
cp /etc/xdg/openbox/rc.xml /home/$KIOSK_USER/.config/openbox/rc.xml
# Modify the rc.xml to strip decorations for all windows (brute force approach for total kiosk feel)
sed -i 's/<decor>yes<\/decor>/<decor>no<\/decor>/g' /home/$KIOSK_USER/.config/openbox/rc.xml

chown -R $KIOSK_USER:$KIOSK_USER /home/$KIOSK_USER/.config

# 6. CONFIGURE LIGHTDM (Auto Login)
echo ">>> Configuring LightDM Auto-Login..."
cat <<EOF > /etc/lightdm/lightdm.conf
[Seat:*]
autologin-user=$KIOSK_USER
autologin-user-timeout=0
user-session=openbox
greeter-session=lightdm-gtk-greeter
EOF

# 7. BOOT SPLASH (PLYMOUTH) & GRUB
echo ">>> Configuring Boot Splash (Plymouth)..."

# Create a custom theme directory
THEME_DIR="/usr/share/plymouth/themes/aol-connect"
mkdir -p $THEME_DIR

# Create the .plymouth file
cat <<EOF > $THEME_DIR/aol-connect.plymouth
[Plymouth Theme]
Name=AOL Connect
Description=Connecting to America Online...
ModuleName=script

[script]
ImageDir=$THEME_DIR
ScriptFile=$THEME_DIR/aol-connect.script
EOF

# Create the script file (Text based logic)
cat <<EOF > $THEME_DIR/aol-connect.script
# Simple script to display text centered
Window.SetBackgroundTopColor(0.75, 0.75, 0.75); # Win95 Gray
Window.SetBackgroundBottomColor(0.75, 0.75, 0.75);

fun refresh_callback ()
  {
    # No animation logic needed for static text, keeps it safe
  }
  
Plymouth.SetRefreshFunction (refresh_callback);

# Create text image
text_image = Image.Text("Connecting to America Online...", 1, 1, 1); 
# Center it
text_x = Window.GetWidth() / 2 - text_image.GetWidth() / 2;
text_y = Window.GetHeight() / 2 - text_image.GetHeight() / 2;
sprite = Sprite(text_image);
sprite.SetX(text_x);
sprite.SetY(text_y);
EOF

# Register and select the theme
plymouth-set-default-theme -R aol-connect

# Modify GRUB
echo ">>> Configuring GRUB..."
sed -i 's/GRUB_TIMEOUT=[0-9]*/GRUB_TIMEOUT=0/' /etc/default/grub
sed -i 's/GRUB_CMDLINE_LINUX_DEFAULT="[^"]*"/GRUB_CMDLINE_LINUX_DEFAULT="quiet splash"/' /etc/default/grub
update-grub

# 8. FINISH
echo "----------------------------------------------------------------"
echo "SETUP COMPLETE."
echo "The system mimics AOL 6.0 using a local Chromium Kiosk."
echo "Rebooting in 5 seconds..."
echo "----------------------------------------------------------------"
sleep 5
reboot
