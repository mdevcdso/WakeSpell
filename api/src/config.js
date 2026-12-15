export const SPELLS = ["lightning", "tornado", "shield"];

// API → ESP32 : { "id": "...", "spell": "tornado" }
export const SPELL_TOPIC = "wakespell/spell";
// ESP32 → API, une fois la LED allumée : { "id": "..." }
export const ACK_TOPIC = "wakespell/ack";

export const mqttConfig = {
  url: process.env.MQTT_URL ?? "mqtt://localhost:1883",
  options: {
    username: process.env.MQTT_USER,
    password: process.env.MQTT_PASSWORD,
    reconnectPeriod: 1000,
  },
};
