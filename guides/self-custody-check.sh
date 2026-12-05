#!/bin/bash
# Dry run of guides/self-custody.md against the v0.34.16 release archive.
# Runs in an Ubuntu 24.04 container with --network none. Commands are copied from the guide;
# only interactive input (passphrases, cards) is fed from files.
#
# Put this script and btx-0.34.16-x86_64-linux-gnu.tar.gz into one directory and run it in an
# Ubuntu 24.04 container that has python3 and no network, with that directory mounted at /t:
#   podman run --rm --network none -v "$PWD":/t:Z <ubuntu-24.04-image-with-python3> \
#     bash /t/self-custody-check.sh
# It never touches a real wallet: every wallet it makes is new and lives inside the container.
# Every check prints PASS or FAIL; the last line counts the failures.
set -u
R=/t; cd ~
pass() { echo "PASS: $*"; }
fail() { echo "FAIL: $*"; FAILS=$((FAILS+1)); }
FAILS=0
step() { echo; echo "===== $* ====="; }

step "§5.2 session checks"
ip -br addr; swapon --show; grep -w persistent /proc/cmdline; echo "(end checks)"

step "§5.3 unpack and start offline"
V=0.34.16; cd ~ && cp $R/btx-$V-x86_64-linux-gnu.tar.gz . && sha256sum btx-$V-*.tar.gz
tar xzf btx-$V-x86_64-linux-gnu.tar.gz && mkdir -m 700 ~/cold ~/out
ls ~
~/btx-$V/bin/btxd -datadir=$HOME/cold -daemon -server=1 -listen=0 -connect=0 -dnsseed=0 -fixedseeds=0 -networkactive=0 -modelnet=0 -swapnet=0 -autoupdate=0 -softwareexpiry=0
echo "btxd exit: $?"
C="$HOME/btx-$V/bin/btx-cli -datadir=$HOME/cold"; $C -rpcwait -rpcwaittimeout=120 getblockcount; $C getconnectioncount
if [ "$($C getblockcount 2>/dev/null)" = 0 ] && [ "$($C getconnectioncount 2>/dev/null)" = 0 ]; then pass "§5 node offline, both counts 0"; else fail "§5 node start"; tail -30 ~/cold/debug.log; fi
$C getnetworkinfo | grep -E '"version"|subversion|networkactive'

step "help texts"
$C help exportwalletbundle | head -15
$C help restorewalletbundle | head -30
$C help backupwallet | head -8

# ---------- §6 ----------
step "§6 make wallet dry1"
W=dry1
PASS1='correct horse battery staple dice words'
printf '%s\n%s\n' "$PASS1" "$PASS1" > $R/pass2.txt
cat > $R/s6b.sh <<'EOF'
[ -n "$W" ] || echo "STOP: set W first"
IFS= read -rsp "Passphrase: " P; echo; IFS= read -rsp "Again: " P2; echo
[ -n "$W" ] && [ -n "$P" ] && [ "$P" = "$P2" ] && printf 'wallet_name=%s\npassphrase=%s\nload_on_startup=false\n' "$W" "$P" | $C -named -stdin createwallet || echo "STOP: start again"
printf '%s\n' "$P" | $C -rpcwallet=$W -stdinwalletpassphrase walletpassphrase 1800; unset P P2
for i in $(seq 20); do $C -rpcwallet=$W getnewaddress; done > ~/out/$W-receive.txt
for i in $(seq 5); do $C -rpcwallet=$W getrawchangeaddress; done > ~/out/$W-change.txt
$C -rpcwallet=$W listdescriptors | grep -o '\[[0-9a-f]\{8\}/' | head -1 | cut -c2-9     # the fingerprint
EOF
source $R/s6b.sh < $R/pass2.txt
FP=$($C -rpcwallet=$W listdescriptors | grep -o '\[[0-9a-f]\{8\}/' | head -1 | cut -c2-9)
echo "fingerprint=$FP"; wc -l ~/out/$W-receive.txt ~/out/$W-change.txt; head -2 ~/out/$W-receive.txt
$C -rpcwallet=$W getwalletinfo | grep -E 'unlocked_until|encrypted|private_keys'
[ "$(wc -l < ~/out/$W-receive.txt)" = 20 ] && [ -n "$FP" ] && pass "§6.2 wallet, 20+5 addresses, fingerprint" || fail "§6.2"
echo "-- wrong second entry must print STOP:"
printf 'aaa\nbbb\n' | { W=dry9; source $R/s6b.sh; } 2>&1 | grep STOP && pass "§6.2 mismatch stops" || fail "§6.2 mismatch did not stop"
rm -f ~/out/dry9-*

step "§6.3 export seed, cards"
$C -rpcwallet=$W exportwalletbundle $HOME/$W.json | grep first_receive_address; head -1 ~/out/$W-receive.txt
A1=$($C -rpcwallet=$W exportwalletbundle $HOME/x.json | grep -o '"first_receive_address": *"[^"]*"' | cut -d'"' -f4); rm -f ~/x.json
[ "$A1" = "$(head -1 ~/out/$W-receive.txt)" ] && pass "§6.3 first address matches" || fail "§6.3 first address"
python3 -I -c 'import json,sys;s=json.load(open(sys.argv[1]))["pq_master_seed"].upper();g=lambda t:" ".join(t[i:i+4] for i in range(0,32,4));print("CARD 1:",g(s[:32]));print("CARD 2:",g(s[32:]))' ~/$W.json | tee $R/cards.txt
python3 -I -c 'import json,sys;print(sorted(json.load(open(sys.argv[1])).keys()))' ~/$W.json
cp ~/$W.json $R/bundle-dry1.json
rm ~/$W.json
CARD1=$(sed -n 's/^CARD 1: //p' $R/cards.txt); CARD2=$(sed -n 's/^CARD 2: //p' $R/cards.txt)

step "§11 fingerprint from cards == listdescriptors fingerprint"
FP2=$(printf '%s\n%s\n' "$CARD1" "$CARD2" | { read -rp "Card 1: " A; read -rp "Card 2: " B; printf '%s%s' "$A" "$B" | python3 -I -c 'import sys,hashlib;print(hashlib.sha256(bytes.fromhex(sys.stdin.read())).hexdigest()[:8])'; unset A B; })
echo "card fingerprint=$FP2"
[ "$FP" = "$FP2" ] && pass "§2/§11 fingerprint = first 4 bytes of SHA-256(seed)" || fail "fingerprint mismatch ($FP vs $FP2)"

step "§6.5 lock and backup"
$C -rpcwallet=$W walletlock && $C -rpcwallet=$W backupwallet $HOME/out/$W.wallet.bak && ls -la ~/out && pass "§6.5 backupwallet" || fail "§6.5"
grep -c "$(python3 -I -c 'import json;print(json.load(open("/t/bundle-dry1.json"))["pq_master_seed"])')" ~/out/$W.wallet.bak && fail "seed in plaintext in backupwallet file" || pass "seed not in plaintext in .wallet.bak"

# ---------- §8 ----------
step "§8.1 restore from cards"
printf '%s\n%s\n' "$CARD1" "$CARD2" > $R/cardsin.txt
cat > $R/s81.sh <<'EOF'
read -rp "Card 1: " A; read -rp "Card 2: " B; S=$(printf '%s%s' "$A" "$B" | tr -d ' ' | tr 'A-F' 'a-f'); echo ${#S}     # must be 64
printf '{"format":"btx-wallet-bundle","version":1,"network":"main","birthday":1,"pq_master_seed":"%s"}\n' "$S" > $HOME/r.json; unset S A B
printf 'wallet_name=chk\nbundle_file=%s\nrescan=false\nwallet_passphrase=check-only\n' "$HOME/r.json" | $C -named -stdin restorewalletbundle; rm $HOME/r.json
EOF
source $R/s81.sh < $R/cardsin.txt
printf 'check-only\n' | $C -rpcwallet=chk -stdinwalletpassphrase walletpassphrase 300 && $C -rpcwallet=chk keypoolrefill 100
FPc=$($C -rpcwallet=chk listdescriptors | grep -o '\[[0-9a-f]\{8\}/' | head -1 | cut -c2-9); echo "chk fingerprint=$FPc"
[ "$FPc" = "$FP" ] && pass "§8.1 fingerprint" || fail "§8.1 fingerprint"
OK=0; BAD=0
for a in $(cat ~/out/$W-receive.txt ~/out/$W-change.txt); do $C -rpcwallet=chk getaddressinfo $a | grep -q '"ismine": true' && OK=$((OK+1)) || { BAD=$((BAD+1)); echo "FAIL $a"; }; done
echo "ok=$OK bad=$BAD"; [ $BAD = 0 ] && [ $OK = 25 ] && pass "§8.1 all 25 addresses ismine" || fail "§8.1 addresses"

step "§8.2 restore from backup file"
$C restorewallet bak $HOME/out/$W.wallet.bak
printf '%s\n' "$PASS1" | $C -rpcwallet=bak -stdinwalletpassphrase walletpassphrase 5 && echo "PASSPHRASE OK"
printf 'wrong\n' | $C -rpcwallet=bak -stdinwalletpassphrase walletpassphrase 5 && fail "wrong passphrase accepted" || pass "wrong passphrase refused"
printf '%s\n' "$PASS1" | $C -rpcwallet=bak -stdinwalletpassphrase walletpassphrase 60
BAD=0; for a in $(cat ~/out/$W-receive.txt ~/out/$W-change.txt); do $C -rpcwallet=bak getaddressinfo $a | grep -q '"ismine": true' || BAD=$((BAD+1)); done
[ $BAD = 0 ] && pass "§8.2 backup file: all addresses ismine" || fail "§8.2 $BAD addresses"
$C -rpcwallet=bak walletlock

# ---------- §11 spend from cards alone ----------
step "§11 rebuild address lists from cards"
sed 's/wallet_name=chk/wallet_name=old/' $R/s81.sh > $R/s81old.sh
source $R/s81old.sh < $R/cardsin.txt
printf 'check-only\n' | $C -rpcwallet=old -stdinwalletpassphrase walletpassphrase 300 && $C -rpcwallet=old keypoolrefill 100
mkdir -p ~/out2
for i in $(seq 20); do $C -rpcwallet=old getnewaddress; done > ~/out2/$W-receive.txt
for i in $(seq 5); do $C -rpcwallet=old getrawchangeaddress; done > ~/out2/$W-change.txt
diff ~/out/$W-receive.txt ~/out2/$W-receive.txt && diff ~/out/$W-change.txt ~/out2/$W-change.txt && pass "§11 rebuilt lists identical in same order" || fail "§11 lists differ"
echo "scan string:"; (cd ~/out2 && echo "[$(sed 's/.*/"addr(&)"/' $W-receive.txt $W-change.txt | paste -sd, -)]" | cut -c1-200)

# ---------- §12 browser wallet file ----------
step "§12 restore a .btxwallet file"
mkdir -p /media/ubuntu/OLDKEY
# stand-in for a browser wallet file: a fresh bundle plus extra fields
$C -named createwallet wallet_name=browser load_on_startup=false >/dev/null
BADDR=$($C -rpcwallet=browser getnewaddress)
$C -rpcwallet=browser exportwalletbundle $HOME/b.json >/dev/null
python3 -I -c 'import json,sys;b=json.load(open(sys.argv[1]));b["descriptors"]=["mr(pqhd(XXXX/0h/0h/0/*))#abcd"];b["created_by"]="btx.dev web wallet";json.dump(b,open(sys.argv[2],"w"),indent=1)' ~/b.json "/media/ubuntu/OLDKEY/wallet-2026.btxwallet.json"
rm ~/b.json; $C unloadwallet browser >/dev/null
echo "-- raw file restored directly (expected to fail if extra fields are refused):"
printf 'wallet_name=rawtry\nbundle_file=%s\nrescan=false\nwallet_passphrase=check-only\n' "/media/ubuntu/OLDKEY/wallet-2026.btxwallet.json" | $C -named -stdin restorewalletbundle 2>&1 | head -5
W=web; F="/media/ubuntu/OLDKEY/wallet-2026.btxwallet.json"
python3 -I -c 'import json,sys;b=json.load(open(sys.argv[1]));k=("format","version","network","birthday","pq_master_seed","first_receive_address");json.dump({x:b[x] for x in k if x in b},open(sys.argv[2],"w"));print(b.get("network"),b.get("first_receive_address"))' "$F" $HOME/r.json
RES=$(printf 'wallet_name=old12\nbundle_file=%s\nrescan=false\nwallet_passphrase=check-only\n' "$HOME/r.json" | $C -named -stdin restorewalletbundle); echo "$RES"; rm $HOME/r.json
echo "$RES" | grep -q "$BADDR" && pass "§12 restore result names browser address" || fail "§12 first_receive_address"
printf 'check-only\n' | $C -rpcwallet=old12 -stdinwalletpassphrase walletpassphrase 300 && $C -rpcwallet=old12 keypoolrefill 100
[ "$($C -rpcwallet=old12 getnewaddress)" = "$BADDR" ] && pass "§12 rebuilt first address = browser address" || fail "§12 rebuilt list"
echo "-- tampered first_receive_address must be refused:"
python3 -I -c 'import json,sys;b=json.load(open(sys.argv[1]));b["first_receive_address"]=sys.argv[3];k=("format","version","network","birthday","pq_master_seed","first_receive_address");json.dump({x:b[x] for x in k if x in b},open(sys.argv[2],"w"))' "$F" $HOME/t.json "$(head -1 ~/out/dry1-receive.txt)"
printf 'wallet_name=tamper\nbundle_file=%s\nrescan=false\nwallet_passphrase=check-only\n' "$HOME/t.json" | $C -named -stdin restorewalletbundle 2>&1 | head -3 && echo "(exit above)"
$C listwallets | grep -q tamper && fail "§12 tampered file accepted" || pass "§12 node checks seed against address"
echo "-- birthday in milliseconds (Jpp trap):"
python3 -I -c 'import json;print(json.load(open("/t/bundle-dry1.json")).get("birthday"))'

$C stop; sleep 5; pgrep btxd && fail "btxd still running" || pass "§5.4 clean stop"

# ---------- §9 on regtest ----------
step "§9 sign offline (regtest stand-in: one node, wallet 'sign' restored from .wallet.bak)"
mkdir -m 700 ~/rt
~/btx-$V/bin/btxd -regtest -datadir=$HOME/rt -daemon -server=1 -listen=0 -connect=0 -dnsseed=0 -fixedseeds=0 -modelnet=0 -swapnet=0 -autoupdate=0 -matmulvalidation=economic -matmulrcexecution=cpu-diagnostic -fallbackfee=0.0001
R2="$HOME/btx-$V/bin/btx-cli -regtest -datadir=$HOME/rt"; $R2 -rpcwait -rpcwaittimeout=120 getblockcount
W=rt1
printf '%s\n%s\n' "$PASS1" "$PASS1" | { C="$R2"; source $R/s6b.sh; }
C="$R2"
printf '%s\n' "$PASS1" | $C -rpcwallet=$W -stdinwalletpassphrase walletpassphrase 600
$C -rpcwallet=$W walletlock && $C -rpcwallet=$W backupwallet $HOME/out/$W.wallet.bak
$C -named createwallet wallet_name=miner >/dev/null
MA=$($C -rpcwallet=miner getnewaddress)
$C generatetoaddress 110 $MA >/dev/null; echo "height $($C getblockcount)"
A1=$(sed -n 1p ~/out/$W-receive.txt); A3=$(sed -n 3p ~/out/$W-receive.txt)
$C -rpcwallet=miner sendtoaddress $A1 1.5 && $C generatetoaddress 1 $MA >/dev/null
SCAN=$($C scantxoutset start "[\"addr($A1)\"]"); echo "$SCAN" | head -20
TXID=$(echo "$SCAN" | python3 -I -c 'import json,sys;u=json.load(sys.stdin)["unspents"][0];print(u["txid"])')
VOUT=$(echo "$SCAN" | python3 -I -c 'import json,sys;u=json.load(sys.stdin)["unspents"][0];print(u["vout"])')
$C unloadwallet $W >/dev/null
mkdir -p ~/tr && cd ~/tr
btxcli() { $C "$@"; }
$C createpsbt "[{\"txid\":\"$TXID\",\"vout\":$VOUT}]" "[{\"$A3\":1.4999}]" > tx.raw
$C -stdin utxoupdatepsbt < tx.raw > tx.psbt
$C -stdin decodepsbt < tx.psbt | grep -E '"fee"'
echo "-- analyzepsbt:"; $C analyzepsbt "$(cat tx.psbt)" | head -20
$C restorewallet sign $HOME/out/$W.wallet.bak
$C -stdin decodepsbt < tx.psbt | grep -c '"address"'
printf '%s\n' "$PASS1" | $C -rpcwallet=sign -stdinwalletpassphrase walletpassphrase 120
$C -rpcwallet=sign -stdin walletprocesspsbt < tx.psbt > signed.json; $C -rpcwallet=sign walletlock
python3 -I -c 'import json,sys;print(json.load(open(sys.argv[1]))["psbt"])' signed.json > signed.psbt
$C -stdin finalizepsbt < signed.psbt > final.json
python3 -I -c 'import json,sys;d=json.load(open(sys.argv[1]));assert d["complete"];print(d["hex"])' final.json > final.hex && pass "§9 finalize complete" || fail "§9 finalize"
echo "hex length: $(wc -c < final.hex)"
TMA=$(printf '["%s"]\n' "$(cat final.hex)" | $C -stdin testmempoolaccept); echo "$TMA"
echo "$TMA" | grep -q '"allowed": true' && pass "§9 testmempoolaccept allowed" || fail "§9 testmempoolaccept"
$C getaddressinfo $A3 2>/dev/null | head -2
$C -rpcwallet=sign getaddressinfo $A3 | grep ismine
echo "-- low fee variant (0.000001):"
$C createpsbt "[{\"txid\":\"$TXID\",\"vout\":$VOUT}]" "[{\"$A3\":1.499999}]" > low.raw
$C -stdin utxoupdatepsbt < low.raw > low.psbt
printf '%s\n' "$PASS1" | $C -rpcwallet=sign -stdinwalletpassphrase walletpassphrase 120
$C -rpcwallet=sign -stdin walletprocesspsbt < low.psbt | python3 -I -c 'import json,sys;print(json.load(sys.stdin)["psbt"])' > lows.psbt; $C -rpcwallet=sign walletlock
$C -stdin finalizepsbt < lows.psbt | python3 -I -c 'import json,sys;print(json.load(sys.stdin)["hex"])' > low.hex
printf '["%s"]\n' "$(cat low.hex)" | $C -stdin testmempoolaccept
echo "-- send for real:"; $C -stdin sendrawtransaction < final.hex && pass "§9 sendrawtransaction -stdin" || fail "§9 send"
$C stop

echo; echo "TOTAL FAILS: $FAILS"
