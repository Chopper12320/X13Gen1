# Thinkpad X13 Gen 1 Touch
Hackintosh EFI working for the Thinkpad X13 Gen 1.

This is a working EFI for macOS Sequoia 15.8 for the Thinkpad X13 Gen 1. Please ensure that you have a bootable installer first, and the EFI folder here should replace that. This is untested on all other versions than sequoia 15.8. If this helps you please consider donating at the bottom BTC address, as it was a huge pain in the a$$ getting this to work.

**Hardware this works with:**
- CPU: Quad-Core Intel Core i7 vPro
- GPU: Intel HD Graphics CFL CRB 
- Display: The Touchscreen default 13.3 inch HD display
- Ram: 16GB DDR4 2666Mhz
- Battery: Sunwoda 5B10W13926
- Wireless: Stock Intel Wireless Card
- Stock Trackpad Works.


**What is confirmed NOT Working:**
- Airdrop (this will never work phone to Thinkpad, but I have used it laptop to phone)
- Screen Mirroring for iPhone
- Handoff

**What YOU will need to do to make this work:**
You will need to download GenSMBios for your operating system, and run it.

1. Select Option 3 "Generate SMBios"
2. Input the System Product Name "MacBookPro16,3" and nothing else.
3. Enter / Generate the SMBios Info
4. Save this info somewhere
4. Open the config.plist from /EFI/OC/config.plist in a text editor.
5. You will need to add the SMBios values into the config.plist for each key.
<key>SystemSerialNumber</key>, <key>SystemUUID</key>, <key>ROM</key>, <key>MLB</key>.

**PAY SPECIAL ATTENTION TO THE ROM KEY AS IT IS A DATA VALUE, NOT A STRING. YOU WILL NEED TO CONVERT THE VALUE SMBIOS GENERATES TO A BASE64 VALUE.**

6. Save the config.plist where it is.
7. Copy the entire EFI folder from this repo onto your installation stick / drive, replacing everything from the existing.
8. Boot the MacOS installer drive, ensure the hardware is correctly identified for installing MacOS, and install. The first few reboots will need to be direct back to the installation media, rather than allowing the reboot to immediately attempt booting the OS.

**Now you have working MacOS on a Lenovo Thinkpad X13 Gen 1. If you have questions, just ask**
If this helped you, please consider donating for future works below:

BTC address: bc1qmkpqh5l4p8pkckwney6adxheyltcr9nhcgeegr
