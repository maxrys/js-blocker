
## Version 3.3

Codebase has been improved.  
Translations have been improved.

## Version 3.2

Codebase has been improved.  
Bug fixes.

## Version 3.1

UI has been improved.  
Codebase has been improved.  
Bug fixes.

## Version 3.0

Added the ability to enable each script individually.

Instead of removing the entire group of inherited rules, each subsequent rule is now removed individually.

Script blocking now extends to the following cases:
- attributes with values starting with `javascript:` will be removed from any element (e.g., links);
- any iframe with a `srcdoc` attribute will be removed;
- any iframe with a `src` attribute starting with `data:text/html` will be removed;
- any iframe with a `src` attribute starting with `data:application/xhtml+xml` will be removed;
- any iframe with a `src` attribute starting with `blob:` will be removed.

UI has been improved.  
Codebase improvements.

## Version 2.5

Import/Export features have been improved.  
Codebase has been improved.

## Version 2.4

Added "External Script Detector" interface.  
UI has been improved.  
Codebase has been improved.

## Version 2.3

UI has been improved.  
Codebase has been improved.

## Version 2.2

Improved DOM tree scanning.

## Version 2.1

Bug fixes.

## Version 2.0

Expiration Time for Rules has been added.  
Architecture has been rewritten.  
Experimental iCloud support has been removed.  
UI has been improved.  
Codebase has been improved.

## Version 1.14

UI has been improved.  
Codebase has been improved.

## Version 1.13

UI has been improved.  
Codebase has been improved.

## Version 1.12

Bugs have been fixed.  
UI has been improved.  
Codebase has been improved.

## Version 1.11

Translation into Belarusian has been added.  
Codebase and file structure have been improved.

## Version 1.10

Codebase and file structure have been improved.  
Return of support for macOS versions:
- 11 (Big Sur)
- 12 (Monterey)
- 13 (Ventura)
- 14 (Sonoma)
- 15 (Sequoia)
- 26 (Tahoe)
and higher.

## Version 1.9

Codebase and file structure have been improved.  
Full migration to SwiftUI.

## Version 1.8

Codebase improvements.  
Updating documentation.

## Version 1.7

Codebase improvements.

## Version 1.6

Minor changes in the main application interface.  
Codebase improvements.

## Version 1.5

Fixed backward compatibility to work with OS version starting from Big Sur.  
Added experimental iCloud sync mode.

## Version 1.4

Added crash protection when working with the database.  
Application code cleaned and improved.  
Preparation for future CloudKit implementation.

## Version 1.3

Main Application has been improved:
- links to domains have been added;
- search field has been added;
- export/import has been implemented.

## Version 1.2

Main Popup has been improved:
- the button for opening the main application has been added;
- the section for subdomains has been improved.

## Version 1.1

Main Popup has been ported to SwiftUI.

## Version 1.0

First release.
