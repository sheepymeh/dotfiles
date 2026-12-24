#!/bin/zsh
set -xeuo pipefail

# https://www.alfredapp.com/help/troubleshooting/indexing/terminal-full-disk-access/
cd "$(dirname -- "$0")"
. ../posix-common/config.sh


open "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_AllFiles"
sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template | sudo tee /etc/pam.d/sudo_local > /dev/null


open ./restrictions.mobileconfig


sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsigned off
sudo /usr/libexec/ApplicationFirewall/socketfilterfw --setallowsignedapp off


sudo nvram StartupMute=%01
sudo defaults write /Library/Preferences/com.apple.loginwindow LoginwindowText "If found, please email me at jiayang@tuta.io"


NEW_HOSTNAME="koito"
sudo scutil --set ComputerName "$NEW_HOSTNAME"
sudo scutil --set LocalHostName "$NEW_HOSTNAME"
sudo scutil --set HostName "$NEW_HOSTNAME"
dscacheutil -flushcache


sudo pmset -a womp 0


sudo defaults write /Library/Preferences/.GlobalPreferences AppleICUForce24HourTime -bool true
sudo sysadminctl -use12HourClockForLoginWindow off


sudo launchctl disable "system/com.apple.ReportCrash"
sudo launchctl disable "system/com.apple.DiagnosticsReporter"


osascript -e 'tell application "System Events" to tell appearance preferences' \
	-e 'set recent documents limit to 0' \
	-e 'set recent applications limit to 0' \
	-e 'set recent servers limit to 0' \
	-e 'end tell'

defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock orientation left
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0.3
defaults write com.apple.dock tilesize -int 32

defaults write com.apple.dock mru-spaces -bool false  # disable spaces sorting

# Hot Corners
defaults write com.apple.dock wvous-bl-corner -int 10  # put display to sleep
defaults write com.apple.dock wvous-bl-modifier -int 0  # no modifier key
defaults write com.apple.dock wvous-br-corner -int 4   # show desktop
defaults write com.apple.dock wvous-br-modifier -int 0

osascript -e 'tell app "System Events" to tell appearance preferences to set dark mode to true'
defaults write -g AppleAccentColor -int 5
defaults write -g AppleHighlightColor -string "0.796078 0.650980 0.968627 Other"
defaults write -g AppleHighlightedTextColor -string "0.117647 0.117647 0.180392 Other"
defaults write -g AppleIconAppearanceTintColor -string "Other"
defaults write -g AppleIconAppearanceCustomTintColor -string "0.796078 0.650980 0.968627 1.0"

defaults write com.apple.finder FXRemoveOldTrashItems -bool true
defaults write com.apple.finder NewWindowTarget -string "PfHm"  # open Finder to ~
defaults write NSGlobalDomain NSRecentDocumentsLimit 0
defaults write com.apple.finder ShowRecentTags -bool false
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"

defaults write com.apple.AdLib allowApplePersonalizedAdvertising -bool false
defaults write com.apple.AdLib allowIdentifierForAdvertising -bool false

defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool true

defaults -currentHost write com.apple.controlcenter Spotlight -int 8
defaults -currentHost write com.apple.controlcenter ShowSuggestions -bool false
defaults -currentHost write com.apple.Spotlight MenuItemHidden -int 1
defaults write com.apple.assistant.support "Search Queries Data Sharing Status" -int 2
defaults write com.apple.Spotlight EnabledPreferenceRules -array \
  "Custom.relatedContents" \
  "System.menuItems"

defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
defaults -currentHost write -g com.apple.mouse.tapBehavior -int 1
defaults write -g com.apple.mouse.doubleClickThreshold -float 0.3

# Keyboard settings
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticInlinePredictionEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write com.apple.HIToolbox AppleFnUsageType -int 1  # globe button to change input source
defaults write -g AppleKeyboardUIMode -int 2                # tab to navigate

defaults write com.apple.iCal "display birthdays calendar" -bool true
defaults write com.apple.iCal "number of hours displayed" -int 16
defaults write com.apple.iCal "Show Week Numbers" -bool true
defaults write com.apple.iCal "TimeZone support enabled" -bool true
defaults write com.apple.iCal CALPrefOverlayCalendarIdentifier -string chinese
defaults write com.apple.iCal DefaultAllDayAlarmOffset -int 32400
defaults write com.apple.iCal DefaultTimedAlarmOffset -int 0
defaults write com.apple.iCal enableTravelAdvisoriesForAutomaticBehavior -bool false

defaults write -g AppleICUForce24HourTime -bool true

defaults write com.apple.tipsd TPSWaitingToShowWelcomeNotification -int 0
defaults write com.apple.tipsd TPSWelcomeNotificationReminderState -int 1

open -a TextEdit
defaults write com.apple.TextEdit RichText -bool false
defaults write com.apple.TextEdit ShowPageBreaks -bool false

defaults write com.apple.AppleIntelligenceReport reportDuration -int 0

# Window management shortcuts
defaults write -g NSUserKeyEquivalents -dict-add '\033Window\033Fill' '~^\UF700'
defaults write -g NSUserKeyEquivalents -dict-add '\033Window\033Move & Resize\033Left' '~^\UF702'
defaults write -g NSUserKeyEquivalents -dict-add '\033Window\033Move & Resize\033Right' '~^\UF703'

# Safari developer tools
defaults write com.apple.Safari IncludeDevelopMenu -bool true
defaults write com.apple.Safari DeveloperMenuVisibility -bool true
defaults write com.apple.Safari WebKitDeveloperExtrasEnabledPreferenceKey -bool true
defaults write com.apple.Safari WebKitPreferences.developerExtrasEnabled -bool true


TERMINAL_THEME=catppuccin-mocha
curl -fsSL "https://raw.githubusercontent.com/catppuccin/Terminal.app/main/themes/$TERMINAL_THEME.terminal" -o /tmp/$TERMINAL_THEME.terminal
open /tmp/$TERMINAL_THEME.terminal
sleep 1
defaults write com.apple.Terminal "Default Window Settings" -string "$TERMINAL_THEME"
defaults write com.apple.Terminal "Startup Window Settings" -string "$TERMINAL_THEME"


NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew analytics off
brew update
brew install --yes anki basictex bazelisk betterdisplay bitwarden firefox font-jetbrains-mono keepingyouawake latexindent lulu middleclick music-decoy openlogi owncloud pygments python@3 ruff shellcheck signal uv verilator visual-studio-code zed
brew pin --cask firefox
eval "$(/usr/libexec/path_helper)"

for app_path in \
	"/Applications/BetterDisplay.app" \
	"/Applications/Bitwarden.app" \
	"/Applications/Firefox.app" \
	"/Applications/KeepingYouAwake.app" \
	"/Applications/MiddleClick.app" \
	"/Applications/Music Decoy.app" \
	"/System/Applications/Calendar.app" \
	"/System/Applications/Mail.app" \
	"/System/Applications/TextEdit.app"
do
	osascript -e "tell application \"System Events\" to make login item at end with properties {path:\"$app_path\", hidden:false}"
done


mkdir -p ~/Library/Preferences/ownCloud
cp ../config/ownCloud/sync-exclude.lst ~/Library/Preferences/ownCloud

cp zprofile.sh ~/.zprofile

mkdir -p ~/.config

cp -r ../config/zed ~/.config


git_config
cat >> ~/.gitignore_global <<-'EOF'
	.DS_Store
	._*
	.Spotlight-V100
	.Trashes
	.fseventsd
	.TemporaryItems
	.apdisk
	Icon?
	.AppleDouble
EOF
git config --global core.excludesfile ~/.gitignore_global


cat > ~/Library/KeyBindings/DefaultKeyBinding.dict <<-EOF
	{
	    /* Home/End -> Start/End of Line */
	    "\UF729"  = "moveToBeginningOfLine:";
	    "\UF72B"  = "moveToEndOfLine:";
	    "$\UF729" = "moveToBeginningOfLineAndModifySelection:";
	    "$\UF72B" = "moveToEndOfLineAndModifySelection:";

	    /* Ctrl + Home/End -> Top/Bottom of Document */
	    "^\UF729" = "moveToBeginningOfDocument:";
	    "^\UF72B" = "moveToEndOfDocument:";
	    "^$\UF729" = "moveToBeginningOfDocumentAndModifySelection:";
	    "^$\UF72B" = "moveToEndOfDocumentAndModifySelection:";

	    /* Page Up/Page Down -> Move Cursor with Scroll */
	    "\UF72C"  = "pageUp:";
	    "\UF72D"  = "pageDown:";
	    "$\UF72C" = "pageUpAndModifySelection:";
	    "$\UF72D" = "pageDownAndModifySelection:";
	}
EOF


source <(curl https://gist.githubusercontent.com/kamui545/c810eccf6281b33a53e094484247f5e8/raw/c4f32fd8ed4bea9629b84b2858357d735192c75a/dock_functions.sh)
declare -a DOCK_APPS=(
	'/Applications/Firefox.app'
	'/System/Applications/Calendar.app'
	'/System/Applications/Mail.app'
	'/Applications/Visual Studio Code.app'
	'/System/Applications/Utilities/Terminal.app'
);
clear_dock
disable_recent_apps_from_dock
for app in "${DOCK_APPS[@]}"; do
	add_app_to_dock "$app"
done
add_folder_to_dock "$HOME/Downloads" -a 2 -d 1 -v 2

killall Dock Finder ControlCenter SystemUIServer cfprefsd


vscode_config "Library/Application Support/Code/User"
jq 'del(."window.titleBarStyle", ."update.mode")' "$HOME/Library/Application Support/Code/User/settings.json" > /tmp/vsc-settings.json
mv /tmp/vsc-settings.json "$HOME/Library/Application Support/Code/User/settings.json"
vscode_install_ext code


mkdir -p "$HOME/Library/Application Support/Mozilla/NativeMessagingHosts"
open -a Firefox
firefox_config /Applications/Firefox.app/Contents/Resources/distribution Library/Application\ Support/Firefox/Profiles
jq 'del(.policies.Preferences."browser.tabs.inTitlebar")' "/Applications/Firefox.app/Contents/Resources/distribution/policies.json" > /tmp/ff-settings.json
mv /tmp/ff-settings.json "/Applications/Firefox.app/Contents/Resources/distribution/policies.json"
sed -i '' '/font\.name/d' ~/Library/Application\ Support/Firefox/Profiles/*.default-release/user.js


sudo tlmgr update --self
sudo tlmgr install \
	collection-binextra \
	collection-fontsrecommended \
	collection-latex \
	collection-latexrecommended \
	collection-latexextra \
	collection-mathscience \
	collection-plaingeneric \
	collection-bibtexextra \
	collection-pictures \
	collection-publishers \
	minted \
	latexmk \
	biber


curl -o /tmp/adguard_dns.mobileconfig "https://adguard-dns.io$(curl 'https://adguard-dns.io/public_api/v1/dns/mobile_config' \
  --json '{"dns_proto_type":"DOT","filtering_type":"DEFAULT","exclude_wifi_networks":[""],"exclude_domain":[""]}' | jq -r '.download_link')"
open /tmp/adguard_dns.mobileconfig


# Battery > Charging > Charge Limit
# General > AirDrop & Continuity > iPhone Widgets/AirPlay Receiver
# General > AutoFill & Passwords
# Menu Bar
# Privacy & Security > Location Services > System Services
# Displays > Advanced...
# Keyboard > Turn keyboard backlight off after inactivity
