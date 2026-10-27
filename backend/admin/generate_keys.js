// Admin Key Generator for JAMB CBT Premium Direct Edition
// Generates an Ed25519 keypair for offline verifiable entitlements

const crypto = require('crypto');

function generateKeys() {
  console.log('========================================================');
  console.log('JAMB CBT Premium Direct Edition — Keypair Generator');
  console.log('========================================================\n');

  // Generate Ed25519 Keypair
  const { publicKey, privateKey } = crypto.generateKeyPairSync('ed25519');

  // Extract raw 32-byte public key and 32-byte private seed
  const pubDer = publicKey.export({ type: 'spki', format: 'der' });
  // In SPKI DER format for Ed25519, the last 32 bytes are the raw public key
  const rawPubKey = pubDer.subarray(pubDer.length - 32);

  const privDer = privateKey.export({ type: 'pkcs8', format: 'der' });
  // In PKCS#8 DER format for Ed25519, the last 32 bytes are the raw private seed
  const rawPrivKey = privDer.subarray(privDer.length - 32);

  const pubKeyHex = rawPubKey.toString('hex');
  const privKeyHex = rawPrivKey.toString('hex');

  console.log('1. SUPABASE EDGE FUNCTION SECRET (Private Key):');
  console.log('   Run in Supabase CLI or add in Supabase Dashboard > Edge Functions > Secrets:');
  console.log(`   ENTITLEMENT_PRIVATE_KEY_HEX=${privKeyHex}\n`);

  console.log('2. FLUTTER APP CONFIGURATION (Public Key):');
  console.log('   Add this public key into your AppConstants (lib/config/constants.dart):');
  console.log(`   static const String entitlementPublicKeyHex = '${pubKeyHex}';\n`);

  console.log('========================================================');
  console.log('Keep the private key strictly secret! Never embed it in the Flutter APK.');
  console.log('========================================================');

  return { pubKeyHex, privKeyHex };
}

if (require.main === module) {
  generateKeys();
}

module.exports = { generateKeys };
