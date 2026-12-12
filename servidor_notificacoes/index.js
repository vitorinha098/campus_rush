// Servidor de notificações do Campus Rush (RC6 + B9)
//
// Porquê um servidor? No plano Spark do Firebase não há Cloud Functions, e a
// app NÃO pode enviar pushes diretamente (precisaria da chave da conta de
// serviço, que é secreta e não pode ir para o repositório — RC12).
//
// Como funciona:
//   1. A app (ou o painel de admin) cria um documento em `pedidos_notificacao`
//      com estado "pendente".
//   2. Este servidor está à escuta dessa coleção, envia a push por FCM e marca
//      o pedido como "enviado" (ou "erro").
//
// Tipos de pedido suportados:
//   - recorde_ultrapassado → para um jogador (campo destinatarioUid)  [automático]
//   - broadcast            → para todos (tópico "anuncios_globais")   [admin]
//   - grupo                → para todos os users com um dado role     [admin]
//
// Correr:  npm install  &&  npm start
// Requer o ficheiro service-account.json nesta pasta (NUNCA fazer commit dele).

const admin = require('firebase-admin');
const path = require('path');

const serviceAccount = require(path.join(__dirname, 'service-account.json'));

admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });

const db = admin.firestore();
const messaging = admin.messaging();

const TOPICO_GLOBAL = 'anuncios_globais';

/** Monta a mensagem FCM comum a todos os tipos. */
function construirMensagem(pedido) {
  return {
    notification: {
      title: pedido.titulo || 'Campus Rush',
      body: pedido.corpo || '',
    },
    // A app lê data.rota para abrir o ecrã certo ao tocar na notificação
    data: { rota: pedido.rota || '/menu' },
    android: { priority: 'high' },
  };
}

async function tokenDoUtilizador(uid) {
  const doc = await db.collection('users').doc(uid).get();
  return doc.exists ? doc.get('fcmToken') : null;
}

async function processarPedido(doc) {
  const pedido = doc.data();
  const mensagem = construirMensagem(pedido);
  let enviados = 0;

  switch (pedido.tipo) {
    case 'recorde_ultrapassado': {
      const token = await tokenDoUtilizador(pedido.destinatarioUid);
      if (!token) throw new Error('Destinatário sem token FCM');
      await messaging.send({ ...mensagem, token });
      enviados = 1;
      break;
    }

    case 'broadcast': {
      await messaging.send({ ...mensagem, topic: pedido.topico || TOPICO_GLOBAL });
      enviados = -1; // desconhecido (tópico)
      break;
    }

    case 'grupo': {
      // Ex.: { tipo: 'grupo', role: 'player' }
      const users = await db.collection('users').where('role', '==', pedido.role).get();
      const tokens = users.docs.map((u) => u.get('fcmToken')).filter(Boolean);
      if (tokens.length === 0) throw new Error('Nenhum utilizador com token neste grupo');
      const resposta = await messaging.sendEachForMulticast({ ...mensagem, tokens });
      enviados = resposta.successCount;
      break;
    }

    default:
      throw new Error(`Tipo de pedido desconhecido: ${pedido.tipo}`);
  }

  await doc.ref.update({
    estado: 'enviado',
    enviados,
    enviadoEm: admin.firestore.FieldValue.serverTimestamp(),
  });
  console.log(`✔ ${pedido.tipo} (${doc.id}) enviado`);
}

db.collection('pedidos_notificacao')
  .where('estado', '==', 'pendente')
  .onSnapshot(
    (snapshot) => {
      snapshot.docChanges().forEach(async (change) => {
        if (change.type !== 'added') return;
        try {
          await processarPedido(change.doc);
        } catch (erro) {
          console.error(`✖ ${change.doc.id}: ${erro.message}`);
          await change.doc.ref.update({ estado: 'erro', erro: erro.message });
        }
      });
    },
    (erro) => console.error('Erro na escuta do Firestore:', erro),
  );

console.log('Servidor de notificações à escuta de pedidos_notificacao...');
