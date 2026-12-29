// Comprueba firestore.rules contra el emulador. Uso: npm test (en reglas/).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  setLogLevel,
  updateDoc,
} from 'firebase/firestore';

let entorno;

const progreso = (cambios = {}) => ({
  xp: 100, monedas: 20, rapidas: 0, relampago: 0,
  retos: ['r1'], compras: [], movimientos: ['+2 · Partida · saldo 20'],
  ultimoDia: 20000, racha: 1, diaGanado: 20000, ganadoHoy: 2,
  diaAnuncio: 0, anunciosHoy: 0, diaAzar: 0,
  niveles: { 2048: 3 }, equipado: { avatar: 'cohete' },
  nombre: null, envios: ['id-1'],
  actualizado: serverTimestamp(),
  ...cambios,
});

const como = (uid) => entorno.authenticatedContext(uid).firestore();
const sinSesion = () => entorno.unauthenticatedContext().firestore();
const ficha = (db, uid) => doc(db, 'jugadores', uid);

before(async () => {
  setLogLevel('silent'); // los rechazos son lo esperado
  entorno = await initializeTestEnvironment({
    projectId: 'demo-numina',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
beforeEach(async () => {
  await entorno.clearFirestore();
  await assertSucceeds(setDoc(ficha(como('ana'), 'ana'), progreso()));
});
after(() => entorno?.cleanup());

test('cada jugador lee, cambia y borra lo suyo', async () => {
  const ana = ficha(como('ana'), 'ana');
  await assertSucceeds(getDoc(ana));
  await assertSucceeds(setDoc(ana, progreso({ monedas: 25, nombre: 'Ana' })));
  await assertSucceeds(deleteDoc(ana));
});

test('puede consultar su documento aunque aún no exista', async () => {
  await assertSucceeds(getDoc(ficha(como('beto'), 'beto')));
});

test('otro jugador no puede leer, cambiar, crear ni borrar lo ajeno', async () => {
  const beto = como('beto');
  await assertFails(getDoc(ficha(beto, 'ana')));
  await assertFails(setDoc(ficha(beto, 'ana'), progreso({ monedas: 0 })));
  await assertFails(deleteDoc(ficha(beto, 'ana')));
  await assertFails(setDoc(ficha(beto, 'carla'), progreso()));
});

test('sin sesión no se accede a nada', async () => {
  const db = sinSesion();
  await assertFails(getDoc(ficha(db, 'ana')));
  await assertFails(setDoc(ficha(db, 'ana'), progreso()));
  await assertFails(deleteDoc(ficha(db, 'ana')));
});

test('nadie puede listar a los jugadores', async () => {
  await assertFails(getDocs(collection(como('ana'), 'jugadores')));
  await assertFails(getDocs(collection(sinSesion(), 'jugadores')));
});

test('el resto de la base está cerrado', async () => {
  const db = como('ana');
  await assertFails(getDoc(doc(db, 'otra', 'x')));
  await assertFails(setDoc(doc(db, 'otra', 'x'), { a: 1 }));
  await assertFails(setDoc(doc(db, 'jugadores', 'ana', 'sub', 'x'), { a: 1 }));
});

const invalidos = {
  'monedas negativas': { monedas: -50 },
  'monedas como texto': { monedas: '20' },
  'monedas con decimales': { monedas: 1.5 },
  'XP desmesurada': { xp: 1000000001 },
  'racha negativa': { racha: -1 },
  'rapidas como texto': { rapidas: 'x' },
  'relampago como texto': { relampago: 'x' },
  'ultimoDia como texto': { ultimoDia: 'x' },
  'diaGanado como texto': { diaGanado: 'x' },
  'ganadoHoy como texto': { ganadoHoy: 'x' },
  'diaAnuncio como texto': { diaAnuncio: 'x' },
  'anunciosHoy como texto': { anunciosHoy: 'x' },
  'diaAzar como texto': { diaAzar: 'x' },
  'campo desconocido': { admin: true },
  'nombre demasiado largo': { nombre: 'a'.repeat(25) },
  'demasiados movimientos': { movimientos: Array(51).fill('x') },
  'demasiados retos': { retos: Array(501).fill('x') },
  'niveles que no son un mapa': { niveles: [1] },
  'fecha inventada': { actualizado: new Date(0) },
};
for (const [caso, cambios] of Object.entries(invalidos)) {
  test(`rechaza ${caso}`, async () => {
    await assertFails(setDoc(ficha(como('ana'), 'ana'), progreso(cambios)));
    await assertFails(updateDoc(ficha(como('ana'), 'ana'), {
      actualizado: serverTimestamp(), ...cambios,
    }));
  });
}
