# one-runtime-survey

The claim under test: the screens in this corpus are drawn by one runtime, the player's, and no sample carries a renderer of its own.

- Magazine: [All of It, on One Runtime](https://makemind.dev/en/build/one-runtime-for-everything)

## What is here

- `survey.sh` — reads its sibling samples and prints what each one ships: how many servers, how many bundles, whether it carries a copy of the runtime, and which `mcp_server` it pins; what kind of device stands behind each screen; and how many captures of the drawn screen each sample keeps whose check opens AppPlayer.
- `captures/survey.txt` — the table `survey.sh` writes.
- `verify.sh` — the check.

Its subject is the corpus, so it is the one sample that reads the others. It needs the other sample folders beside it.

## Verify

```bash
bash verify.sh
```

Fails if any sample carries a runtime copy or a Flutter app of its own, if fewer than thirty samples are surveyed, if the servers span more than one major version of `mcp_server`, if fewer than three kinds of device stand behind the screens or no sample drives a real board over a serial port (the survey reads code, so no board has to be attached), or if a sample whose check opens AppPlayer keeps no capture of what the player drew. Samples without a screen are checked by their own `verify.sh`: `course_server` and `course_client` by their step outputs in `captures/`, `mcp_server_first` by `dart test`.
