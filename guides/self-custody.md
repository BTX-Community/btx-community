# BTX self-custody: a practical guide

*Written by [Jpp-matata](https://github.com/Jpp-matata), published here with his permission under
[CC BY 4.0](../LICENSE-CONTENT). The commands were dry-run against the v0.34.18 release; see
[How this guide was checked](#how-this-guide-was-checked) at the end.*

**In five lines**
1. Make your savings wallet on an offline computer with the official BTX node software, checked by you, not in a third-party wallet app.
2. Encrypt it, write its seed on paper (and steel) in two halves, and keep two encrypted backups in separate places.
3. Before it holds a coin, restore it from the paper on a fresh boot, on another day. No pass, no funding.
4. Prove it with a small deposit and an offline-signed test spend, then move real amounts in tranches, checking every address against paper.
5. Check it once a year, and leave a letter with no secrets in it, so someone you trust can recover it.

Coins in the old btx.dev browser wallet: see §12.

Every command named here exists in v0.34.18, the current release on the official GitHub page (checked 15 Dec 2026).

---

## 1. Why your own node, not an app

- Your node checks every block and every coin itself. An app shows you what its server says.
- No company learns your addresses, balances and IP address together.
- The program that holds your keys is a file you checked by its hash. It cannot change under you, and it does not depend on anyone's server being up.

## 2. Five ideas first

- **Seed.** 32 random bytes, shown as 64 hex characters. Every key and address of the wallet, receive and change, comes from it. **The seed is the wallet.**
- **Passphrase.** It encrypts the wallet file. It does **not** protect the seed: anyone with the seed can spend without it.
- **Fingerprint.** 8 hex characters that name a seed without revealing it (the first 4 bytes of its SHA-256). Write it on every card.
- **No xpub on BTX.** An online machine cannot work out your addresses. "Watch-only" means a list of addresses made in advance, so make enough at the start.
- **Coins.** A wallet holds separate coins (UTXOs). Post-quantum signatures are large: each coin you spend adds about 3,800 vbytes (about 0.000038 BTX at 1 sat/vB). One transaction takes at most about 300 coins.

## 3. What you need

- An x86_64 laptop (Intel or AMD; Apple Silicon cannot boot it), 8 GB RAM or more. It never goes online. A cheap used one is fine.
- USB sticks: an Ubuntu 24.04 live stick; a tools stick (the BTX archive, public); two new backup sticks, ideally of two different brands so one bad batch cannot take both; a transfer stick for public files only (address lists, transactions). A USB hub if the laptop has fewer than three free USB ports (§8 needs the live stick and both backup sticks at once).
- Index cards, an archival pen, tamper-evident envelopes, waterproof bags. Recommended: a letter-punch set and small steel plates.
- Dice or the EFF word list, for passphrases.
- Your own online node for balances and broadcasting. A pruned node with no wallet is enough.
- A room with no phones. Close every networked computer while you write cards.

## 4. Get and check the software

1. Download the Ubuntu 24.04 desktop image (not older: the BTX archive needs glibc 2.38 or newer) with `SHA256SUMS` and `SHA256SUMS.gpg`, and verify them as in Ubuntu's own "how to verify" tutorial. Write the image with a tool that verifies after writing, and choose no persistence option.
2. Download `btx-<version>-x86_64-linux-gnu.tar.gz` of the current release from the project's official GitHub release page only. Its `SHA256SUMS` is not signed, so check that the digest shown next to the file, the hash in the release notes (if they list one) and `SHA256SUMS` all agree. If you can, also compare with a hash someone you trust got on their own. Release files have been replaced after publication before: a copy downloaded earlier with a different hash is a replaced build, so don't use it. **Write the full hash on paper.** The hash is the file's identity; a version name is not.
3. Use the current release, never a prerelease. When a new release comes out, repeat the dry run (§6) with it before you rely on it.
4. Copy the archive to the tools stick (name it `TOOLS`) and keep that exact file for every later restore. Name the transfer stick `TRANSFER`.

## 5. Boot offline and start the node offline

1. Unplug any network cable. Boot the live stick (F12, F9 or Esc at power-on). Choose **Try Ubuntu**, never Install, and join no network.
2. Open a terminal (Ctrl+Alt+T), switch off every radio and check the session:
   ```
   nmcli radio all off; sudo rfkill block all
   ip -br addr; swapon --show; grep -w persistent /proc/cmdline; lsblk -o NAME,LABEL | grep -Ei 'casper-rw|writable'
   ```
   The blocked radios and the unplugged cable isolate the laptop. The node talks to its own tools over `lo`, so go on only if `lo` is the only interface with an address, and it shows `127.0.0.1/8` (and normally `::1/128`); other interfaces may be listed as DOWN with none. The last three commands must print nothing. If `lo` lacks `127.0.0.1/8`, run `sudo ip addr add 127.0.0.1/8 dev lo`. If `swapon --show` prints a line, run `sudo swapoff -a` and check again. If either of the last two prints, the stick keeps files after power-off: write it again with no persistence. A plain live session keeps your files in RAM; power-off erases them.
3. Check the archive against your paper, unpack it, and start the node with networking off. Set `V` to the version you checked:
   ```
   V=0.34.18; cd ~ && cp /media/ubuntu/TOOLS/btx-$V-x86_64-linux-gnu.tar.gz . && sha256sum btx-$V-*.tar.gz
   tar xzf btx-$V-x86_64-linux-gnu.tar.gz && mkdir -m 700 ~/cold ~/out
   ~/btx-$V/bin/btxd -datadir=$HOME/cold -daemon -server=1 -listen=0 -connect=0 -dnsseed=0 -fixedseeds=0 -networkactive=0 -modelnet=0 -swapnet=0 -autoupdate=0 -softwareexpiry=0
   C="$HOME/btx-$V/bin/btx-cli -datadir=$HOME/cold"; $C -rpcwait -rpcwaittimeout=120 getblockcount; $C getconnectioncount
   ```
   Both counts must be `0`. If the first call times out, read the last lines of the log (`tail -20 ~/cold/debug.log`) and don't go on. A MatMul "strict-device provider is not ready" warning is normal on a laptop without a supported GPU.
   - `-autoupdate=0` stops update checks (on by default on mainnet), so the file you checked is the one that runs. `-modelnet=0` skips the model helper.
   - `-swapnet=0` keeps the SwapNet trading helper off (on by default from 0.34.17).
   - `-softwareexpiry=0` lets the release start after its built-in expiry date. Online, always use the current release.
4. To end a session: `$C stop`, wait until `pgrep btxd` prints nothing (never `kill -9`), then power off.

## 6. Make the wallet

Do §6 to §8 first with a **throwaway wallet** that you never fund, named `dry1`. This dry run tests the laptop, the sticks and your typing. Skip the steel for it, and shred its cards once it passes. Then do it all again with `cold1` for the real wallet. Every command takes the name from `$W`, so set it first, on its own, in the terminal from §5:
```
W=dry1          # the dry run; for the real wallet: W=cold1
```

1. Choose a passphrase of six or more dice words, with no space before the first word or after the last. You will type it from memory later.
2. Create the wallet encrypted, unlock it, and make addresses in advance. The passphrase never reaches a command line or the shell history:
   ```
   [ -n "$W" ] || echo "STOP: set W first"
   IFS= read -rsp "Passphrase: " P; echo; IFS= read -rsp "Again: " P2; echo
   [ -n "$W" ] && [ -n "$P" ] && [ "$P" = "$P2" ] && printf 'wallet_name=%s\npassphrase=%s\nload_on_startup=false\n' "$W" "$P" | $C -named -stdin createwallet || echo "STOP: start again"
   printf '%s\n' "$P" | $C -rpcwallet=$W -stdinwalletpassphrase walletpassphrase 1800; unset P P2
   for i in $(seq 20); do $C -rpcwallet=$W getnewaddress; done > ~/out/$W-receive.txt
   for i in $(seq 5); do $C -rpcwallet=$W getrawchangeaddress; done > ~/out/$W-change.txt
   $C -rpcwallet=$W listdescriptors | grep -o '\[[0-9a-f]\{8\}/' | head -1 | cut -c2-9     # the fingerprint
   ```
   If `STOP` prints, read the error just above it (the lines after it fail too). `STOP: set W first` means `W` is empty: set it as above, run `rm -f ~/out/-*`, then run the block again. If it says the wallet already exists, set a new name (for example `W=dry2`). Otherwise the two entries differed: run the block again from the top.
3. Export the seed into RAM, print it as two cards, and delete the file:
   ```
   $C -rpcwallet=$W exportwalletbundle $HOME/$W.json | grep first_receive_address; head -1 ~/out/$W-receive.txt
   python3 -I -c 'import json,sys;s=json.load(open(sys.argv[1]))["pq_master_seed"].upper();g=lambda t:" ".join(t[i:i+4] for i in range(0,32,4));print("CARD 1:",g(s[:32]));print("CARD 2:",g(s[32:]))' ~/$W.json
   rm ~/$W.json
   ```
   The first two addresses printed must be the same. If not, stop and write no card.
4. Write card 1 and card 2 by hand in block capitals, groups of four, each with the wallet name, "1 of 2" or "2 of 2", and the fingerprint (the 8 characters printed in step 2). Watch look-alikes (B and 8, 0 and D, 1 and 7). Read each card back against the screen, character by character, then run `clear`. Anyone who saw the screen now holds the wallet.
5. Lock it and write the encrypted backup file:
   ```
   $C -rpcwallet=$W walletlock && $C -rpcwallet=$W backupwallet $HOME/out/$W.wallet.bak
   ```
6. **Paper record** (no secrets): the name, the fingerprint, and enough of the addresses you will use first to recognise them, for example the 7 characters after `btx1z` and the last 12. Optionally add the first 24 characters of `sha256sum ~/out/$W-receive.txt`, to check the list after it travels. This catches a swapped address later.

Files from `exportwalletbundle` and `backupwalletbundle` hold the seed in plain text, even for an encrypted wallet (their help texts say so). Never keep them. Keep the `backupwallet` file. The README prefers `backupwalletbundlearchive`; this guide uses `backupwallet` because inside that archive the seed is protected only by the archive passphrase, while the `backupwallet` file keeps it encrypted under the wallet passphrase you test in §8. Create the wallet encrypted from the start, as above; never run `encryptwallet` on it later.

## 7. Back it up: paper, steel, two encrypted sticks, separate places

1. **Encrypt both backup sticks** (LUKS2). This wipes them: do step 1 only on new sticks (or the dry run's), never on sticks that already hold a wallet you keep. Make all the wallets you need in one boot if you can. To add a wallet to sticks already in use, in this boot or a later one, give it a name not already on the sticks (cold2, cold3, …), do §6 for it, skip step 1 and do step 2. Run `lsblk -o NAME,SIZE,MODEL,TRAN` before and after inserting each stick: the new line is the stick, and in the commands below you replace `sdX` with its name (for example `sdb`). Never pick the laptop's disk or the live stick. The first line unmounts the stick if Ubuntu mounted it; don't use Eject, which can power the stick off.
   ```
   for p in /dev/sdX /dev/sdX?*; do sudo umount "$p" 2>/dev/null; done
   sudo wipefs -a /dev/sdX && sudo cryptsetup luksFormat --type luks2 /dev/sdX
   sudo cryptsetup luksHeaderBackup /dev/sdX --header-backup-file ~/out/luks-header-A.img
   sudo cryptsetup open /dev/sdX bk && sudo mkfs.ext4 -L BACKUP-A /dev/mapper/bk && sudo cryptsetup close bk
   ```
   Repeat for stick B (`luks-header-B.img`, `BACKUP-B`), then `sudo chown ubuntu: ~/out/luks-header-*`. Give the sticks their own passphrase, made like the wallet's.
2. **Copy, then read back from the flash.** For each stick, with `W` set to the wallet you just made:
   ```
   (cd ~/out && sha256sum *; cd ~ && sha256sum btx-$V-x86_64-linux-gnu.tar.gz) > ~/SUMS-$W
   sudo cryptsetup open /dev/sdX bk && sudo mkdir -p /mnt/bk && sudo mount /dev/mapper/bk /mnt/bk && sudo chown ubuntu: /mnt/bk
   [ ! -e /mnt/bk/$W.wallet.bak ] && cp ~/out/* ~/btx-$V-x86_64-linux-gnu.tar.gz /mnt/bk/ && cp ~/SUMS-$W /mnt/bk/SHA256SUMS-$W || echo "STOP: $W is already on this stick"
   sync && sudo umount /mnt/bk && sudo cryptsetup close bk
   ```
   Then open it again read-only, check it and close it before the next stick:
   ```
   sudo cryptsetup open --readonly /dev/sdX bk && sudo mount -o ro /dev/mapper/bk /mnt/bk && (cd /mnt/bk && sha256sum -c SHA256SUMS*)
   sudo umount /mnt/bk; sudo cryptsetup close bk
   ```
   Every line must say `OK`. Each wallet gets its own `SHA256SUMS-<name>` file, so adding a wallet never drops the earlier ones from the check. Always check every `SHA256SUMS*` file: here, in §8 and every year.
3. **Steel** (recommended). Stamp each card half onto its own plate, with the name, the half and the fingerprint. Check each plate against its card.
4. **Separate places.** Use three places, far apart and under different control, so that:
   - any two of them recover the wallet;
   - no single place can spend (count places one person can open as one place);
   - losing any one place still leaves a way back.

   With these pieces that means: two places each hold one card half, its plate and one backup stick; the third holds a sealed envelope with the wallet and stick passphrases, **never a card, a plate or a stick**. The two card places together give both halves; either one plus the third gives a stick and its passphrases. Each place also keeps a copy of the letter (§11). Example layouts, all equally good (card place, card place, envelope place):
   - a home safe, a family member, a safe-deposit box;
   - two trusted people, and a trusted third party or a sealed-envelope service;
   - one copy at home, and two remote places.

   Keep each card set in a tamper-evident envelope inside a waterproof bag. Bring card 1 and card 2 together only for the restore test and a real recovery.

## 8. The restore test, before any funding

On another day, on a fresh boot (a second laptop if you have one), prove that the paper and the stick each work alone. Start as in §5, set `W` to the wallet's name (`W=dry1` for the dry run), then open stick B read-only: `sudo cryptsetup open /dev/sdX bk && sudo mkdir -p /mnt/bk && sudo mount -o ro /dev/mapper/bk /mnt/bk`.

1. **From the cards.** Type them; never from memory:
   ```
   read -rp "Card 1: " A; read -rp "Card 2: " B; S=$(printf '%s%s' "$A" "$B" | tr -d ' ' | tr 'A-F' 'a-f'); echo ${#S}     # must be 64
   printf '{"format":"btx-wallet-bundle","version":1,"network":"main","birthday":1,"pq_master_seed":"%s"}\n' "$S" > $HOME/r.json; unset S A B
   printf 'wallet_name=chk\nbundle_file=%s\nrescan=false\nwallet_passphrase=check-only\n' "$HOME/r.json" | $C -named -stdin restorewalletbundle; rm $HOME/r.json; clear
   printf 'check-only\n' | $C -rpcwallet=chk -stdinwalletpassphrase walletpassphrase 300 && $C -rpcwallet=chk keypoolrefill 100
   $C -rpcwallet=chk listdescriptors | grep -o '\[[0-9a-f]\{8\}/' | head -1 | cut -c2-9
   for a in $(cat /mnt/bk/$W-receive.txt /mnt/bk/$W-change.txt); do $C -rpcwallet=chk getaddressinfo $a | grep -q '"ismine": true' && echo ok || echo "FAIL $a"; done
   ```
   Pass means the fingerprint equals the one on both cards, and every address says `ok`.
2. **From the backup file, with the passphrase typed from memory** (the prompt does not echo it):
   ```
   $C restorewallet bak /mnt/bk/$W.wallet.bak
   $C -rpcwallet=bak -stdinwalletpassphrase walletpassphrase 5 && echo "PASSPHRASE OK"
   ```
   Run the address loop again with `-rpcwallet=bak`, then `$C -rpcwallet=bak walletlock`. For the next wallet in the same boot, use new names (`chk2`, `bak2`).
3. **Read back stick A** too, under its own name, while stick B stays open (§9 step 1 copies from it). Find stick A with `lsblk` as in §7 (here `/dev/sdY`):
   ```
   sudo cryptsetup open --readonly /dev/sdY bkA && sudo mkdir -p /mnt/bkA && sudo mount -o ro /dev/mapper/bkA /mnt/bkA && (cd /mnt/bkA && sha256sum -c SHA256SUMS*)
   sudo umount /mnt/bkA; sudo cryptsetup close bkA
   ```
   Every line must say `OK`.

After a FAIL, retype slowly once. **A wallet that still fails is never funded.** Make a new one. Never "fix" a card from memory.

## 9. Prove it on the network, then move in tranches

Every offline file move uses the transfer stick: insert it on the offline laptop (Ubuntu mounts it at `/media/ubuntu/TRANSFER`), and when done run `cd ~ && sync && sudo umount /media/ubuntu/TRANSFER` before you pull it out. Online, run the commands in the stick's folder.

1. **Test deposit.** At the end of the real wallet's §8 test, with stick B still open, copy the address lists: `cp /mnt/bk/$W-receive.txt /mnt/bk/$W-change.txt /media/ubuntu/TRANSFER/`. Online, if you noted the list's hash, check it with `sha256sum`. Send a small amount to address #1 after comparing it with your paper record.
2. **See it** on your online node. First check the node is synced: in `getblockchaininfo`, `blocks` equals `headers`, `initialblockdownload` is `false`, `is_stale` is `false`, and the best block hash matches a public block explorer. Then:
   ```
   btx-cli scantxoutset start '["addr(<address #1>)"]'
   ```
   It shows confirmed coins only.
3. **Test spend.** On the online node, build an unsigned transaction that pays the coin to your own #3, minus a fee of 0.0001 BTX:
   ```
   btx-cli createpsbt '[{"txid":"<txid>","vout":<n>}]' '[{"<address #3>":<amount minus 0.0001>}]' > tx.raw
   btx-cli -stdin utxoupdatepsbt < tx.raw > tx.psbt
   btx-cli -stdin decodepsbt < tx.psbt          # check the outputs and the "fee"
   ```
   The `fee` must be at least 0.00004 BTX for each coin spent (each coin adds about 3,800 vbytes, §2, and the default minimum relay fee is 1 sat/vB); 0.0001 BTX is enough for one coin. A node without the wallet cannot size an unsigned P2MR spend, so `analyzepsbt` shows the fee but no size; the exact `vsize` and `fees` appear in the `testmempoolaccept` result after signing. Carry `tx.psbt` to the offline laptop. Every offline boot starts empty: start as in §5, set `W=cold1`, open stick B read-only as in §8, insert the transfer stick, then check, sign and finalize:
   ```
   cd /media/ubuntu/TRANSFER && $C restorewallet sign /mnt/bk/$W.wallet.bak
   $C -stdin decodepsbt < tx.psbt                 # every output and the fee, again
   $C -rpcwallet=sign -stdinwalletpassphrase walletpassphrase 120
   $C -rpcwallet=sign -stdin walletprocesspsbt < tx.psbt > signed.json; $C -rpcwallet=sign walletlock
   python3 -I -c 'import json,sys;print(json.load(open(sys.argv[1]))["psbt"])' signed.json > signed.psbt
   $C -stdin finalizepsbt < signed.psbt > final.json
   python3 -I -c 'import json,sys;d=json.load(open(sys.argv[1]));assert d["complete"];print(d["hex"])' final.json > final.hex
   ```
   For another signing in the same boot, skip `restorewallet` (`sign` is still loaded) or restore it as `sign2`. If the last line prints an error, the transaction is not fully signed: stop. Otherwise run `rm signed.json signed.psbt final.json` (they carry the wallet's fingerprint and key paths; keep `tx.psbt` and `final.hex`), unmount the stick and carry `final.hex` back. Online:
   ```
   printf '["%s"]\n' "$(cat final.hex)" | btx-cli -stdin testmempoolaccept     # must say "allowed": true
   ```
   With `"allowed": true` it also shows the exact `vsize` and `fees`. If it says `min relay fee not met`, the fee is too low and the key is fine: rebuild with a higher fee. An "allowed" result proves the key signs; the test spend need not be broadcast. The signed transaction goes in through `-stdin` because a large one is too long for a command line.
4. **Tranches.** Move a first real part. Wait for enough confirmations (more for larger amounts) and for `scantxoutset` to show it, then move the rest. A real spend follows the same route and ends with `btx-cli -stdin sendrawtransaction < final.hex`.

Rules for every move:
- Check each destination against paper before you paste, sign or send. Malware swaps addresses on the clipboard. Your cold-wallet addresses all start `btx1z`, the same for everyone, so compare the characters after it and the end (for example 7 and 12). Never send to a `btxs1…` (shielded) address: the shielded pool is closed.
- On the offline signer, an output that should be yours must show `"ismine": true` in `getaddressinfo`. For an output to another of your cold wallets, compare it with that wallet's list from its backup stick, never from the online machine.
- If you pay less than the coins you spend, add a second output to your next unused change address from `$W-change.txt`, and check offline that it shows `"ismine": true`. Inputs minus outputs is the fee: a forgotten change output turns the whole remainder into fee, and the node's fee limit does not reliably stop it. Check the fee in `decodepsbt` before signing.
- Spend confirmed coins only. Never build on an unconfirmed large transaction.
- At most about 300 coins per transaction. Set the fee once; raising it later on a large transaction is expensive.
- If you hold coins from sources you want kept apart, give each its own cold wallet and never combine them in one transaction; coins never spent together stay unlinked on chain.
- A key ever typed or stored on an online machine or on an online service is exposed: move its coins to a fresh cold wallet.

## 10. Never

- Never put a seed, card, passphrase or backup file on a networked computer or an online service, in a photo, a screenshot, a chat, the clipboard or a synced password manager.
- Never create a cold wallet on your everyday computer, in a virtual machine, on a cloud server, or in a third-party or browser wallet.
- Never fund a wallet that has not passed §8.
- Never keep `exportwalletbundle` or `backupwalletbundle` output.
- Never send to an address you have not checked against paper.
- Never use an unchecked file, a prerelease, or software from a link in a chat.
- Never trust a "helper" who asks for your cards, your passphrase or a photo of them. No genuine helper asks.

## 11. Keep it recoverable for years

**Every year** (one offline boot, about 2 hours):
1. Check each stick, opened read-only as in §8, with `(cd /mnt/bk && sha256sum -c SHA256SUMS*)`. Never bring the sticks together or with the cards.
2. Restore one wallet from a stick with its passphrase typed from memory (§8 step 2). Recall the stick passphrase too.
3. Check the seal on any envelope you left with others. Look at each card and plate where it is kept, without typing it: still legible?
4. Read the notes of every BTX release since last year, for changes to wallet bundles, seed derivation (`pqhd`), P2MR, ML-DSA or the expiry date. If a release announces a height after which ML-DSA spends stop being valid, move to wallets made with that release before it.
5. Update the letter.

**Recall drills:** recall each passphrase 1 week, 1 month and 3 months after you set it, then yearly.

**Every 2–3 years:** make new sticks; flash fades when unpowered, and reading it does not refresh it. Copy from a stick that reads back `OK`, verify the new ones, then destroy the old ones physically.

**Boot kit with each card set:** a live Ubuntu stick and an unencrypted tools stick with the BTX archive, so the cards alone recover the wallet even if no stick opens ("Spend from the cards alone", below). Keep the laptop that passed the dry run if you can.

**Years from now:** first restore the cards offline into the newest official release (hash checked from two sources) and confirm the first addresses match your paper record. If they match, use it. If not, sign offline with your recorded archive and let `testmempoolaccept` on a current node decide.

**For a developer in 20 years** (keep with the letter): each key's 32-byte seed is HKDF-SHA256 over the 32-byte master seed, salt `BTX-PQ-BIP87-HKDF-V1`, info `m/87h` followed by 87h, 0h, 0h, change and index as big-endian 32-bit numbers (h = top bit set) and one algorithm byte (ML-DSA-44 = 0, SLH-DSA-128s = 1); change 0 is receive, 1 is change. That seed is expanded to 128 bytes as SHA-256(seed ‖ counter), the counter a 4-byte little-endian number from 0 to 3, and fed to libbitcoinpqc keygen. Each address is the P2MR Merkle root of an ML-DSA-44 checksig leaf and an SLH-DSA-128s checksig leaf at the same index, bech32m witness v2, prefix `btx1z`. The wallet's descriptor template is `mr(pqhd(<seed>/0h/0h/<change>/*),pk_slh(pqhd(<seed>/0h/0h/<change>/*)))`. Source: `src/pq/pq_keyderivation.cpp`, `src/pqkey.cpp`, `src/wallet/walletutil.cpp`, `src/script/descriptor.cpp` and `src/script/pqm.cpp` of the release you recorded.

**If something goes wrong:**

| What happened | What to do |
|---|---|
| One character unreadable or wrong | Try candidate corrections offline: only the right seed gives the card's fingerprint (command below). Then restore and check the addresses |
| A stick won't open | The other stick, or the cards ("Spend from the cards alone", below) |
| Passphrase forgotten | The cards (they need no passphrase): make a new wallet and move the coins to it, as in "Spend from the cards alone" below |
| A place lost (fire, theft) | What the other two places hold (§7). Then make new wallets and move everything at once |
| You are unavailable | Your heir: the letter and what it points to |

To test a candidate offline, type both cards; it prints the fingerprint, then run `clear`:
```
read -rp "Card 1: " A; read -rp "Card 2: " B; printf '%s%s' "$A" "$B" | python3 -I -c 'import sys,hashlib;print(hashlib.sha256(bytes.fromhex(sys.stdin.read())).hexdigest()[:8])'; unset A B
```

**Spend from the cards alone** (no stick opens, the passphrase is forgotten, or you are the heir):
1. Start as in §5 and set `W` to the name on the cards. Do §8 step 1 without its last line (that address loop needs a stick), with `old` in place of every `chk`, so this wallet cannot be confused with a later check. The fingerprint must equal the one on both cards.
2. Rebuild the address lists. The restored wallet is new, so it gives the same addresses in the same order as in §6:
   ```
   for i in $(seq 20); do $C -rpcwallet=old getnewaddress; done > ~/out/$W-receive.txt
   for i in $(seq 5); do $C -rpcwallet=old getrawchangeaddress; done > ~/out/$W-change.txt
   head -3 ~/out/$W-receive.txt
   ```
   Compare the first addresses with the paper record, then copy both files to the transfer stick (§9).
3. Online, in the stick's folder, look for coins on every address of both lists (set `W` there too):
   ```
   W=cold1          # the name on the cards
   btx-cli scantxoutset start "[$(sed 's/.*/"addr(&)"/' $W-receive.txt $W-change.txt | paste -sd, -)]"
   ```
4. Make a new wallet (§6 to §8) with a name never used before (for example `cold2`), and move the coins to it as in §9 steps 3 and 4. Every offline boot starts empty, so on the signing boot first repeat step 1 above (as `old`), insert the transfer stick and `cd /media/ubuntu/TRANSFER`. Then follow §9 step 3 without `restorewallet`, with `-rpcwallet=old` in place of `-rpcwallet=sign` and the passphrase `check-only`.

**The inheritance letter** (no seed, no passphrase, no full address). Date and version it; one copy at each place. It says:
- what exists: the wallet names and what each place holds (a copy need not say where the other places are);
- who can open each place, and when any sealed envelope is released;
- the rule: a wallet's two cards are the wallet, no passphrase needed; never type them into a computer that has ever been online;
- the software: the release name and the full SHA-256 you recorded, started offline as in §5, and this guide for the steps ("Spend from the cards alone" in §11);
- the warning: no genuine helper ever asks for the cards, a passphrase or a photo of them;
- if you want, who to ask: a technically able person you trust in person.

## 12. Moving out of the btx.dev browser wallet

The btx.dev browser wallet is discontinued. Its balance now shows "—" because the page can no longer reach a chain API. The coins are on the chain, not in the website, and its `.btxwallet` file still controls them.

- **The file is the wallet.** It holds the seed in plain text (`pq_master_seed`), with no passphrase. Anyone with a copy can spend. It has sat on an online computer, so treat it as exposed (§9, last rule).
- **To see the balance meanwhile**, look up the wallet's address (it starts `btx1z`) on a public BTX block explorer, or on your own node: `btx-cli scantxoutset start '["addr(<address>)"]'`.
- **Another wallet app** may import the file, but the seed then stays on an online device. That is fine for small amounts, not for savings.
- **For savings, move the coins to a new cold wallet:**
  1. Make the new wallet first: §6 to §8, with a name never used before (for example `cold1`). It must pass §8. Move a first tranche to it, then prove `cold1` signs (§9 step 3) before you move the rest.
  2. Copy the `.btxwallet` file to a stick used only for it, never the transfer stick. Name the stick `OLDKEY` when you format it, so Ubuntu mounts it at `/media/ubuntu/OLDKEY`.
  3. Start offline as in §5. Insert `OLDKEY` and restore the file as a wallet named `old`. Replace `<file>` with the file's full name (it ends `.btxwallet.json`; press Tab to complete it):
     ```
     W=web; F="/media/ubuntu/OLDKEY/<file>"
     python3 -I -c 'import json,sys;b=json.load(open(sys.argv[1]));k=("format","version","network","birthday","pq_master_seed","first_receive_address");json.dump({x:b[x] for x in k if x in b},open(sys.argv[2],"w"));print(b.get("network"),b.get("first_receive_address"))' "$F" $HOME/r.json
     printf 'wallet_name=old\nbundle_file=%s\nrescan=false\nwallet_passphrase=check-only\n' "$HOME/r.json" | $C -named -stdin restorewalletbundle; rm $HOME/r.json
     printf 'check-only\n' | $C -rpcwallet=old -stdinwalletpassphrase walletpassphrase 300 && $C -rpcwallet=old keypoolrefill 100
     ```
     The line printed must start with `main`. The `first_receive_address` in the restore result must be the address on that line, and it must be the address the browser wallet showed. If either differs, stop. The node checks that the file's seed matches its address. The Python line passes on only the fields the restore needs. It leaves out the file's descriptor lines, which repeat the seed, so a format difference in them cannot block the restore. Then `cd ~ && sudo umount /media/ubuntu/OLDKEY` and pull the stick out before you insert the transfer stick.
  4. Do steps 2 and 3 of "Spend from the cards alone" (§11): rebuild the address lists (the first one must again be the browser wallet's address), then scan them online with `W=web`. If you ever loaded the file into another wallet app or a node, use `seq 100` in both loops.
  5. Move every coin to `cold1`'s next unused receive address, checked against `cold1`'s paper record, as in §9 steps 3 and 4. Every offline boot starts empty, so on the signing boot first repeat step 3 above (unmount and pull `OLDKEY` as it says), then insert the transfer stick and `cd /media/ubuntu/TRANSFER`. Then follow §9 step 3 without `restorewallet`, with `-rpcwallet=old` in place of `-rpcwallet=sign` and the passphrase `check-only`.
  6. When everything has arrived and `scantxoutset` shows it in `cold1`: delete the `.btxwallet` file everywhere (downloads folder, trash, cloud sync, email, chats, clipboard history, and any notes or password manager you pasted it into), and wipe the `OLDKEY` stick (`sudo wipefs -a` and overwrite it, or destroy it). Never receive coins to the old address again.

## 13. Command map

| Step | Commands |
|---|---|
| Start offline, check, stop | `btxd` with the §5 flags; `getblockcount`, `getconnectioncount`, `stop` |
| Create encrypted; unlock, lock | `createwallet` (`-named -stdin`); `walletpassphrase` (`-stdinwalletpassphrase`), `walletlock` |
| Addresses in advance; fingerprint | `getnewaddress`, `getrawchangeaddress`; `listdescriptors` |
| Seed for the cards; backup file | `exportwalletbundle` (into RAM, then delete); `backupwallet` |
| Restore from cards / from file | `restorewalletbundle` + `keypoolrefill` / `restorewallet` |
| Is this address mine? Node synced? | `getaddressinfo`; `getblockchaininfo` |
| See coins, build unsigned | `scantxoutset`; `createpsbt`, `utxoupdatepsbt` |
| Inspect (outputs, fee), sign offline | `decodepsbt`; `walletprocesspsbt`, `finalizepsbt` (into `final.hex`) |
| Check (exact size and fee), then send | `testmempoolaccept`, `sendrawtransaction` (both with `-stdin`, from `final.hex`) |

---

## Not covered

- Third-party wallet apps, browser wallets (apart from moving out of btx.dev, §12), phones, the btx-qt GUI and hardware wallets.
- Multisig and shielded balances.
- Exchanges and withdrawals.
- Setting up and securing your online node.
- Fee strategy beyond the basics.
- Tax, legal or estate advice, and investment advice of any kind.
- A guarantee: the commands match the release named at the top. Run each one yourself with a throwaway wallet before you trust it with real coins.

---

## How this guide was checked

On 15 December 2026 the commands were run as written against the v0.34.18 Linux archive from the
official release page, SHA-256 `b5e5703e877b0dd162d390eea60ec5c7b58d70059a6943835926b0b1b593e07d`
(the same in the GitHub digest and in the unsigned `SHA256SUMS`), in an Ubuntu 24.04 container with
no network. The first run, on 5 December 2026 against v0.34.16 (`9bbfff06…`), gave the same results.
Passphrases and cards were fed from files instead of typed.

| Section | Result |
|---|---|
| §5 | The node starts with every flag listed; `getblockcount` and `getconnectioncount` both `0`; `stop` ends it cleanly |
| §6 | Encrypted wallet, 20 receive and 5 change addresses; two different passphrase entries print `STOP`; the first address of the export equals the first of the list; the backup file does not contain the seed in plain text |
| §2, §11 | The fingerprint from `listdescriptors` equals the first 8 hex characters of SHA-256 of the seed typed from the cards |
| §8 | From the cards and from the backup file: same fingerprint, all 25 addresses `"ismine": true`; a wrong passphrase is refused |
| §11 | A wallet restored from the cards rebuilds the same 25 addresses in the same order |
| §12 | A bundle file with an extra descriptor field is refused (`BTX wallet bundle descriptors must contain receive and change descriptor strings`); after the Python filter it restores and names the browser address; a file whose `first_receive_address` does not match its seed is refused (`does not match pq_master_seed`) |
| §9 | On regtest (the same commands with `-regtest`): `createpsbt`, `utxoupdatepsbt`, signing with a wallet restored from the backup file, `finalizepsbt` complete; `testmempoolaccept` allowed one input, one output at `vsize` 3873 with a fee of 0.0001; a fee of 0.000001 is refused with `min relay fee not met, 100 < 3873`; `sendrawtransaction` sends it |

Not checked: booting a live stick, the radio and session checks of §5 step 2, the USB and LUKS steps
of §7 and §8, and a spend on mainnet. The §12 test used a bundle exported by the node, not a file
made by the btx.dev browser wallet.

To repeat it, run [`self-custody-check.sh`](self-custody-check.sh) as its header describes. It
prints `PASS` or `FAIL` for every check above; the run on 5 December 2026 ended with
`TOTAL FAILS: 0`.
