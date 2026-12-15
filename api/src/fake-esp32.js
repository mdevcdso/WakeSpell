// Remplace l'ESP32 quand on n'a pas la carte : mêmes messages, la LED est un log
import mqtt from "mqtt";
import { ACK_TOPIC, SPELL_TOPIC, mqttConfig } from "./config.js";

const client = mqtt.connect(mqttConfig.url, mqttConfig.options);
client.on("connect", () => {
  client.subscribe(SPELL_TOPIC);
  console.log("Faux ESP32 prêt");
});
client.on("error", (error) => console.error(`MQTT : ${error.message}`));
client.on("message", (topic, payload) => {
  const { id, spell } = JSON.parse(payload.toString());
  console.log(`LED allumée (${spell})`);
  client.publish(ACK_TOPIC, JSON.stringify({ id }));
});

process.on("SIGTERM", () => client.end());
