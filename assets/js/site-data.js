/*
 * VxPanel – zentrale Seitendaten
 * ------------------------------------------------------------
 * Hier änderst du Links, Spiele und VPS-Beispiele, ohne HTML anzufassen.
 * Leere Link-Felder ("") bleiben auf der Seite als "Bald verfügbar" markiert.
 */
window.VXPANEL_DATA = {
  links: {
    // Sobald das Panel live ist, hier die echte Adresse eintragen, z. B.:
    // panel: "https://panel.vxpanel.de",
    panel: "",

    // Sobald der Discord existiert, hier die Einladung eintragen, z. B.:
    // discord: "https://discord.gg/xxxxxxxx",
    discord: ""
  },

  // Beispielauswahl für die Spiele-Vorschau.
  // "category" muss einer der Werte aus gameCategories sein.
  // "tone" ist nur die Farbvariante der Kachel (1–6).
  gameCategories: ["Sandbox", "Survival", "Shooter", "Rollenspiel", "Simulation"],

  games: [
    { name: "Minecraft", category: "Sandbox", detail: "Java & Bedrock", glyph: "MC", tone: 1 },
    { name: "FiveM", category: "Rollenspiel", detail: "GTA V Multiplayer", glyph: "5M", tone: 5 },
    { name: "Rust", category: "Survival", detail: "Open World", glyph: "RU", tone: 6 },
    { name: "Counter-Strike 2", category: "Shooter", detail: "Community-Server", glyph: "CS", tone: 2 },
    { name: "ARK: Survival Ascended", category: "Survival", detail: "Dino-Abenteuer", glyph: "AR", tone: 3 },
    { name: "Palworld", category: "Survival", detail: "Kreaturen & Basen", glyph: "PW", tone: 4 },
    { name: "Valheim", category: "Survival", detail: "Wikinger-Koop", glyph: "VH", tone: 1 },
    { name: "DayZ", category: "Shooter", detail: "Hardcore-Survival", glyph: "DZ", tone: 6 },
    { name: "Garry's Mod", category: "Sandbox", detail: "Mods & Spielmodi", glyph: "GM", tone: 2 },
    { name: "Terraria", category: "Sandbox", detail: "2D-Abenteuer", glyph: "TE", tone: 4 },
    { name: "Satisfactory", category: "Simulation", detail: "Fabrik-Bau", glyph: "SF", tone: 5 },
    { name: "Project Zomboid", category: "Survival", detail: "Zombie-Survival", glyph: "PZ", tone: 3 },
    { name: "7 Days to Die", category: "Survival", detail: "Horden-Überleben", glyph: "7D", tone: 6 },
    { name: "Euro Truck Simulator 2", category: "Simulation", detail: "Convoy", glyph: "ET", tone: 2 },
    { name: "Space Engineers", category: "Sandbox", detail: "Weltraum-Bau", glyph: "SE", tone: 3 },
    { name: "Enshrouded", category: "Rollenspiel", detail: "Action-RPG", glyph: "EN", tone: 4 }
  ],

  // Beispielhafte Konfigurationen – keine echten Produkte und keine echten Preise.
  vpsPlans: [
    {
      name: "VPS Starter",
      cpu: "2 vCPU",
      ram: "4 GB RAM",
      storage: "80 GB NVMe",
      text: "Für kleine Projekte, Bots und Testserver.",
      price: "Preis folgt"
    },
    {
      name: "VPS Performance",
      cpu: "4 vCPU",
      ram: "8 GB RAM",
      storage: "160 GB NVMe",
      text: "Für mehrere Dienste und wachsende Communities.",
      price: "Preis folgt"
    },
    {
      name: "Rootserver",
      cpu: "8 vCPU",
      ram: "32 GB RAM",
      storage: "2 × 1 TB NVMe",
      text: "Volle Kontrolle über Betriebssystem und Hardware.",
      price: "Preis folgt"
    }
  ]
};
