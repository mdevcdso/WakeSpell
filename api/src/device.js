import { randomUUID } from "node:crypto";
import { ACK_TOPIC, SPELL_TOPIC } from "./config.js";

export class DeviceError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

// Envoie un sort à l'ESP32 et attend sa confirmation
export class Device {
  constructor(client, timeoutMs = 2000) {
    this.client = client;
    this.timeoutMs = timeoutMs;
    this.pending = new Map();
    client.on("connect", () => client.subscribe(ACK_TOPIC));
    client.on("message", (topic, payload) => this.handleAck(payload));
  }

  get isConnected() {
    return this.client.connected;
  }

  // Renvoie le temps aller-retour API → ESP32 → API, en millisecondes
  castSpell(spell) {
    if (!this.isConnected) {
      return Promise.reject(new DeviceError(503, "Broker MQTT injoignable"));
    }
    const id = randomUUID();
    const start = performance.now();
    return new Promise((resolve, reject) => {
      const timer = setTimeout(() => {
        this.pending.delete(id);
        reject(new DeviceError(504, "L'ESP32 ne répond pas"));
      }, this.timeoutMs);
      this.pending.set(id, () => {
        clearTimeout(timer);
        resolve(performance.now() - start);
      });
      this.client.publish(SPELL_TOPIC, JSON.stringify({ id, spell }));
    });
  }

  handleAck(payload) {
    let id;
    try {
      id = JSON.parse(payload.toString())?.id;
    } catch {
      return;
    }
    const resolve = this.pending.get(id);
    this.pending.delete(id);
    resolve?.();
  }
}
