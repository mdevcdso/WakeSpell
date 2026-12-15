import assert from "node:assert/strict";
import { EventEmitter } from "node:events";
import { after, before, beforeEach, test } from "node:test";
import { createApp } from "../src/app.js";
import { Device } from "../src/device.js";

// Faux client MQTT : `onSpell` joue le rôle de l'ESP32
class FakeClient extends EventEmitter {
  connected = true;
  onSpell = () => {};
  subscribe() {}
  publish(topic, payload) {
    this.onSpell(JSON.parse(payload));
  }
  ack(payload) {
    this.emit("message", "wakespell/ack", Buffer.from(payload));
  }
}

const client = new FakeClient();
const device = new Device(client, 50);
let server;
let url;

before(async () => {
  server = createApp(device).listen(0);
  await new Promise((resolve) => server.once("listening", resolve));
  url = `http://localhost:${server.address().port}`;
});
after(() => server.close());
beforeEach(() => {
  client.connected = true;
  client.onSpell = () => {};
});

const cast = (body) =>
  fetch(`${url}/spells`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

test("un sort confirmé par l'ESP32 renvoie le temps aller-retour", async () => {
  client.onSpell = ({ id }) => setTimeout(() => client.ack(JSON.stringify({ id })), 10);
  const res = await cast({ spell: "tornado" });
  const body = await res.json();
  assert.equal(res.status, 200);
  assert.equal(body.spell, "tornado");
  assert.ok(body.deviceMs >= 9 && body.deviceMs < 50);
});

test("un sort inconnu est refusé", async () => {
  assert.equal((await cast({ spell: "fireball" })).status, 400);
  assert.equal((await cast({})).status, 400);
});

test("sans réponse de l'ESP32, l'API renvoie 504 et oublie la demande", async () => {
  assert.equal((await cast({ spell: "shield" })).status, 504);
  assert.equal(device.pending.size, 0);
});

test("une confirmation invalide ou inconnue est ignorée", async () => {
  client.onSpell = () => {
    client.ack("pas du json");
    client.ack("null");
    client.ack('{"id":"inconnu"}');
  };
  assert.equal((await cast({ spell: "shield" })).status, 504);
});

test("sans broker MQTT, l'API renvoie 503", async () => {
  client.connected = false;
  assert.equal((await cast({ spell: "lightning" })).status, 503);
  assert.equal((await fetch(`${url}/health`)).status, 503);
});
