# LiquidPulse-V1-External

[Download de nieuwste versie](https://github.com/Brandson-gif/liquidpulse-releases/releases/latest/download/LiquidPulse-V1-External.exe)

De app controleert bij het starten en elke vijf minuten op updates. Bij een nieuwe versie verschijnt op Home **Install update**. Klik daarop om te downloaden, te controleren en opnieuw te starten. Instellingen blijven behouden. Updates worden niet stilzwijgend geïnstalleerd.

## Een update publiceren als beheerder

1. Maak en test lokaal een nieuwe build met een hoger vierdelig versienummer. Gebruik `Source/Build-Update.ps1` uit je bewaarde ontwikkelpakket; dat verhoogt het nummer automatisch.
2. Open de map [incoming](https://github.com/Brandson-gif/liquidpulse-releases/tree/main/incoming), kies **Add file → Upload files**, en upload uitsluitend `LiquidPulse-V1-External.exe`.
3. Commit de upload naar `main`. De workflow **Publish uploaded LiquidPulse** maakt automatisch de ZIP, `update.json` en een nieuwe release. De release wordt pas gepubliceerd nadat alle bestanden zijn geüpload.
4. Controleer onder **Actions** of de workflow groen is. Dezelfde of een lagere versie wordt geweigerd. Een mislukte upload blijft een conceptrelease; de workflow kan opnieuw worden uitgevoerd.

De broncode van de app wordt niet door deze publicatieworkflow geüpload. Deze repository bevat de distributiebestanden en het publicatiescript. Houd de repository openbaar, bewaar deze naam en beveilig je GitHub-account.

Een update uitbrengen is iets anders dan Roblox-compatibiliteit repareren. Gebruik de Nederlandse onderhoudshandleiding in je ontwikkelpakket. Oude versies met een andere bestands-/assemblynaam moeten deze versie eenmalig handmatig downloaden.

Dit systeem gebruikt [GitHub Actions](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows) en [GitHub Releases](https://docs.github.com/en/repositories/releasing-projects-on-github/managing-releases-in-a-repository).
