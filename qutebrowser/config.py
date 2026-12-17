# c.qt.force_software_rendering = 'chromium'
import os

config.load_autoconfig()

# Colours follow the desktop theme: sway/apply-qutebrowser-colors.sh rewrites
# this file on every theme change and asks a running qutebrowser to reload.
_theme = os.path.expanduser('~/.local/state/bubblegum/qutebrowser-colors.py')
if os.path.exists(_theme):
    config.source(_theme)

# Tab bar text is 2pt larger than the 10pt default.
c.fonts.tabs.selected = '12pt default_family'
c.fonts.tabs.unselected = '12pt default_family'

# Use Brave Search for address-bar searches and new tabs.
c.url.searchengines = {
    'DEFAULT': 'https://search.brave.com/search?q={}',
}
c.url.default_page = 'https://search.brave.com/'
c.url.start_pages = ['https://search.brave.com/']
