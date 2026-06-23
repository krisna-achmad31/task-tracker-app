/**
 * In-memory data store for tasks.
 *
 * This intentionally avoids a real database because backend complexity is
 * NOT the focus of this technical test. It is isolated behind a small
 * function-based API so swapping it for a real DB (Postgres/Mongo) later
 * would only require changing this file - controllers stay untouched.
 */
const { v4: uuid } = require('uuid');

const STATUS = {
  PENDING: 'pending',
  DONE: 'done',
};

/** @type {{id:string,title:string,description:string,status:string,createdAt:string,updatedAt:string}[]} */
let tasks = [
  {
    id: uuid(),
    title: 'Design onboarding flow',
    description: 'Create wireframes for the new user onboarding experience.',
    status: STATUS.PENDING,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 24 * 3).toISOString(),
    updatedAt: new Date(Date.now() - 1000 * 60 * 60 * 24 * 3).toISOString(),
  },
  {
    id: uuid(),
    title: 'Integrate BLE printer SDK',
    description: 'Connect POS app to thermal printer via Bluetooth Low Energy.',
    status: STATUS.DONE,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 24 * 2).toISOString(),
    updatedAt: new Date(Date.now() - 1000 * 60 * 60 * 24 * 1).toISOString(),
  },
  {
    id: uuid(),
    title: 'Write API documentation',
    description: 'Document all REST endpoints for the mobile team.',
    status: STATUS.PENDING,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 24).toISOString(),
    updatedAt: new Date(Date.now() - 1000 * 60 * 60 * 24).toISOString(),
  },
  {
    id: uuid(),
    title: 'Fix RFID scan debounce bug',
    description: 'Scanner fires duplicate reads when tag stays in range too long.',
    status: STATUS.DONE,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 12).toISOString(),
    updatedAt: new Date(Date.now() - 1000 * 60 * 60 * 6).toISOString(),
  },
  {
    id: uuid(),
    title: 'Setup CI pipeline for Flutter app',
    description: 'Add lint, test, and build stages on every pull request.',
    status: STATUS.PENDING,
    createdAt: new Date(Date.now() - 1000 * 60 * 60 * 5).toISOString(),
    updatedAt: new Date(Date.now() - 1000 * 60 * 60 * 5).toISOString(),
  },
];

function getAll() {
  // Return newest first, copy to avoid accidental external mutation.
  return [...tasks].sort((a, b) => new Date(b.createdAt) - new Date(a.createdAt));
}

function getById(id) {
  return tasks.find((t) => t.id === id) || null;
}

function create({ title, description }) {
  const now = new Date().toISOString();
  const task = {
    id: uuid(),
    title,
    description,
    status: STATUS.PENDING,
    createdAt: now,
    updatedAt: now,
  };
  tasks.push(task);
  return task;
}

function updateStatus(id, status) {
  const task = getById(id);
  if (!task) return null;
  task.status = status;
  task.updatedAt = new Date().toISOString();
  return task;
}

function remove(id) {
  const index = tasks.findIndex((t) => t.id === id);
  if (index === -1) return false;
  tasks.splice(index, 1);
  return true;
}

/** Test-only helper to reset state between test runs. */
function _reset(seed = []) {
  tasks = seed;
}

module.exports = { STATUS, getAll, getById, create, updateStatus, remove, _reset };
