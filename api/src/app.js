import express from "express";
import { SPELLS } from "./config.js";

export function createApp(device) {
  const app = express();
  app.use(express.json());

  app.get("/health", (req, res) => {
    res.status(device.isConnected ? 200 : 503).json({ mqtt: device.isConnected });
  });

  app.post("/spells", async (req, res) => {
    const spell = req.body?.spell;
    if (!SPELLS.includes(spell)) {
      res.status(400).json({ error: `Sort inconnu, attendu : ${SPELLS.join(", ")}` });
      return;
    }
    try {
      const deviceMs = Math.round((await device.castSpell(spell)) * 10) / 10;
      console.log(`${spell} : LED allumée, aller-retour ESP32 ${deviceMs} ms`);
      res.json({ spell, deviceMs });
    } catch (error) {
      console.error(`${spell} : ${error.message}`);
      res.status(error.status ?? 500).json({ error: error.message });
    }
  });

  return app;
}
