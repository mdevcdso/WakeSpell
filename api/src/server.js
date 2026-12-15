import mqtt from "mqtt";
import { createApp } from "./app.js";
import { mqttConfig } from "./config.js";
import { Device } from "./device.js";

const client = mqtt.connect(mqttConfig.url, mqttConfig.options);
client.on("connect", () => console.log("Connecté au broker MQTT"));
client.on("error", (error) => console.error(`MQTT : ${error.message}`));

const port = process.env.PORT ?? 3000;
const server = createApp(new Device(client)).listen(port, () => console.log(`API sur le port ${port}`));

process.on("SIGTERM", () => {
  client.end();
  server.close();
});
