# ISY ITW-4000 earbuds on Linux

Pairing the ISY True Wireless Earphone Pod ITW-4000 on Linux (BlueZ + PipeWire/WirePlumber).
Tested on Arch with WirePlumber 0.5 and a MediaTek MT7922 Bluetooth adapter.

## Symptom

The earbuds pair and connect, then drop the link a few seconds after audio starts:

```
wireplumber: spa.bluez5: Failure in Bluetooth audio transport .../sep1/fd0
bluetoothd:  Unable to get io data for Hands-Free Voice gateway: ... not connected
```

## Fix: audio-only Bluetooth profiles

The earbuds drop the connection when the host negotiates the Hands-Free/Headset (HFP/HSP)
profile alongside A2DP. Restrict WirePlumber to A2DP; this disables the earbuds' microphone.

```sh
mkdir -p ~/.config/wireplumber/wireplumber.conf.d
cp 51-bluez-a2dp-only.conf ~/.config/wireplumber/wireplumber.conf.d/
systemctl --user restart wireplumber
```

Undo: delete the file and restart WirePlumber.

## Pairing

1. Put the earbuds in pairing mode: take both out of the case; one blinks (red/blue).
   No blinking → back in the case, close, take out again. Still nothing → hold the touch
   area on both buds ~10–15 s to reset. No LED at all → charge them.
   Turn off Bluetooth on your phone, or they reconnect there instead.
2. Run `./pair.sh`. It scans for the device named `ITW`, pairs, trusts and connects.
3. Check that the output shows `Bonded: yes`. If it says `Bonded: no`, the link key was not
   stored and the earbuds won't reconnect on their own. This happens with a one-shot
   `bluetoothctl pair` that has no agent; `pair.sh` registers one.
4. Make them the default output:

   ```sh
   wpctl status          # find the "ITW  4000" sink id
   wpctl set-default <id>
   ```

Afterwards taking them out of the case reconnects them automatically.

## Troubleshooting

| Log message | Meaning |
|---|---|
| `br-connection-page-timeout` / `Host is down` | Earbuds are off or in the case |
| `Device ... not available` | Not in pairing mode during the scan |
| `Failure in Bluetooth audio transport` | Profile conflict, see the fix above |
