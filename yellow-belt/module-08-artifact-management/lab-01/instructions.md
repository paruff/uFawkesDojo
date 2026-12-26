# Lab 01: One Image, From Build to Clean-up

**Module**: Yellow Belt, Module 8: Artifact Management
**Estimated Time**: 50 minutes (a guess until learners have timed it), plus image downloads the first time
**Difficulty**: Intermediate (Modules 5 to 7 done)
**Runs against**: [uFawkesDevX v1.5.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.5.0), for its app template

You'll build an image once and follow it: into a registry, through staging, into production,
and out again when it's old. On the way, somebody swaps your image for another one, and you
find out whether production notices.

You do each step by hand, with three short scripts that you can read. In a team, a pipeline
does this. uFawkesPipe's pipeline can't do all of it yet:
[issue 292](https://github.com/uFawkes/uFawkesPipe/issues/292) lists what's missing.

---

## Before you start: three questions from earlier modules

Write your answers down without looking back. Ours are at the end.

1. Module 4: why do staging and production get the same image, not one built for each?
2. Module 6: what does a team get from a golden path that it would otherwise build itself?
3. Module 7: you find a password in an old commit. What do you do first?

---

## Step 1: A registry, an app and a key (10 minutes)

You need Docker, Git, `curl`, `jq` and `cookiecutter`. A registry is a server that stores
images. Yours runs on your own machine. From your uFawkesDojo checkout:

```bash
LAB="$PWD/yellow-belt/module-08-artifact-management/lab-01"
source "$LAB/lib.sh"

docker run -d --name lab-registry -p 127.0.0.1:5005:5005 \
  -e REGISTRY_HTTP_ADDR=0.0.0.0:5005 -e REGISTRY_STORAGE_DELETE_ENABLED=true registry:3
```

`lib.sh` sets a few names, such as `IMAGE`, and small helpers. Have a look at it, then make an
app:

```bash
cd ~/dojo-labs/uFawkesDevX
cookiecutter templates/python-flask-app --no-input \
  project_name="My Artifact App" project_slug="my-artifact-app"
cd my-artifact-app
git init -q -b main
git add .
git commit -q -m "First version"
```

Last, a key pair to sign images with. The private half signs, and the public half checks. Your
key stays on your machine, and nothing is sent to a public service:

```bash
mkdir -p "$KEYS"
export COSIGN_PASSWORD="only-for-this-lab"
cosign generate-key-pair
cosign signing-config create > "$KEYS/signing.json"
ls "$KEYS"
```

✅ **Checkpoint**: you have `cosign.key`, `cosign.pub` and `signing.json`. Which of the first two
may you give to anyone?

---

## Step 2: Build it once, and give it two names (5 minutes)

```bash
FIRST=$(git rev-parse --short=7 HEAD)
docker build -q -t "$IMAGE:$FIRST" .
docker push -q "$IMAGE:$FIRST"
digest "$FIRST"
```

The image now has two names:

- **The tag**, `FIRST`, is the commit it was built from. You chose it, and a person can read it.
- **The digest**, `sha256:...`, is worked out from the content. Change one byte and it's another
  digest.

✅ **Checkpoint**: which of the two names could somebody move to another image? Write down your
guess. Step 5 has the answer.

---

## Step 3: Sign it, and put it in staging (5 minutes)

**Predict**: you haven't signed the image yet. What will `deploy.sh` do?

```bash
bash "$LAB/deploy.sh" staging "$FIRST" || echo "not deployed"
```

Now sign it, by its digest, and try again:

```bash
cosign sign --yes --key cosign.key --signing-config signing.json "$IMAGE@$(digest "$FIRST")"
bash "$LAB/deploy.sh" staging "$FIRST"
sleep 2
curl -s http://localhost:8091/
```

**Expected**: first `REFUSED`, then `staging runs ...` and the app's message.

Open `deploy.sh` and find its four steps. It never builds anything.

---

## Step 4: The same image, in production (5 minutes)

```bash
bash "$LAB/deploy.sh" production "$FIRST"
docker inspect -f '{{.Name}}  {{.Config.Image}}' my-artifact-app-staging my-artifact-app-production
```

**Expected**: both lines end in the same digest. Moving an image on like this is called
**promotion**. What you tried in staging is, byte for byte, what production runs.

✅ **Checkpoint**: from the running container alone, can you say which image it is? And which
commit? Look at how you named the tag.

---

## Step 5: Somebody swaps the image (10 minutes)

Someone gets into the registry. They build their own image and push it under **your** tag:

```bash
GOOD=$(digest "$FIRST")
printf 'FROM %s\nRUN echo "not yours" > /app/extra.txt\n' "$IMAGE:$FIRST" \
  | docker build -q -t "$IMAGE:$FIRST" -
docker push -q "$IMAGE:$FIRST"
echo "before: $GOOD"
echo "now:    $(digest "$FIRST")"
```

The tag is the same, and the image is another one. That's the answer to Step 2: **a tag can
move, a digest can't.**

**Predict** what happens when you deploy the tag again, and what production runs after that:

```bash
bash "$LAB/deploy.sh" production "$FIRST" || echo "not deployed"
docker inspect -f '{{.Config.Image}}' my-artifact-app-production
```

**Expected**: `REFUSED`, and production still runs the digest from before. The signature belongs
to a digest, and nobody has signed this one with your key.

✅ **Checkpoint**: write one sentence. What would have happened if `deploy.sh` ran the tag,
without looking at the signature?

---

## Step 6: Clean up without breaking production (5 minutes)

Your team keeps working. This makes four more versions and pushes them:

```bash
for n in 2 3 4 5; do
  sed -i.bak "s/My Artifact App.* is running/My Artifact App, version $n, is running/" src/app.py && rm src/app.py.bak
  git commit -q -am "Version $n"
  docker build -q -t "$IMAGE:$(git rev-parse --short=7 HEAD)" . > /dev/null
  docker push -q "$IMAGE:$(git rev-parse --short=7 HEAD)"
done
```

Images take up space, so teams delete old ones. A common rule is "keep the newest two".

**Predict**: with that rule and nothing else, which image would you lose, and when would you
notice?

The clean-up script has one more rule. Without `--delete`, it only says what it would do:

```bash
bash "$LAB/cleanup.sh" 2
```

Read the list, then do it:

```bash
bash "$LAB/cleanup.sh" 2 --delete
sleep 2
docker pull -q "$IMAGE@$(digest production)"
```

**Expected**: the oldest tags are gone, and production's image can still be pulled. Its old tag
went, because somebody had moved it to another image. `deploy.sh` had marked the right image as
`production`, and the script keeps what's marked.

The registry hardly got smaller. Your versions share everything but one small file, so there was
little to free. Images that change more, such as with new libraries, take up more.

---

## Step 7: On your own (10 minutes)

Get your newest version into production, properly. No commands from us this time:

- It goes to staging first, and both run the same digest.
- Then clean up again, and keep the newest two.

If `deploy.sh` refuses, read what it says.

---

## Step 8: Check your work

From your uFawkesDojo checkout, in the same terminal:

```bash
bash "$LAB/validate.sh"
```

**Expected**: `Passed : 6`, `Failed : 0`. Each line that fails says what to do next.

---

## Think about it

Write a few sentences. No script checks them.

1. Someone reports a bug in production. How do you get from the running container to the exact
   code?
2. The signature stopped the swapped image. What would the attacker need, to get around it?
3. Which images would your team have to keep for years, and why?

**Compare with ours, after you've written yours:**

1. The container names a digest. The registry says which tag has that digest, and the tag is the
   commit. If the tag has moved, you've lost the way back, so many registries can lock tags.
2. Your private key and its password, or the right to change `deploy.sh` or `cosign.pub`. So
   those need protecting as well as the registry.
3. What production runs, what you might go back to, and whatever a customer or a law asks you to
   keep.

**Answers to the first three questions**: 1. So that what you tried is what your users get. Only
the settings differ. 2. A supported start: the pipeline, the checks and the set-up around the
code. 3. Switch that password off, and make a new one.

---

## Clean up

```bash
docker rm -fv my-artifact-app-staging my-artifact-app-production lab-registry
docker image ls -q "$IMAGE" | sort -u | xargs docker image rm -f
rm -rf ~/dojo-labs/uFawkesDevX/my-artifact-app ~/dojo-labs/artifact-keys
```

---

## Troubleshooting

| Problem | Cause | Fix |
| --- | --- | --- |
| `digest` or `cosign` isn't found, or `IMAGE` is empty | You opened a new terminal | From your uFawkesDojo checkout, run the first two lines of Step 1 again, and the `export` line for `COSIGN_PASSWORD`. Then go back to the app's folder |
| `port is already allocated` for 8091 or 8092 | Module 4's app still runs | `docker rm -f my-first-app-staging my-first-app-production`, or stop what has the port |
| `port is already allocated` for 5005 | Something else uses it | Stop it for now. The lab needs that port |
| `The container name "/lab-registry" is already in use` | You did this lab before | Do **Clean up**, then start again |
| `REFUSED`, and you did sign | You signed another digest, or built again after signing | Sign what the tag means now: `"$IMAGE@$(digest <tag>)"` |
| `cosign` asks for a password | `COSIGN_PASSWORD` isn't set | Run the `export` line in Step 1 |
| `curl` in Step 3 says nothing | The app is still starting | Try again after a few seconds, then `docker logs my-artifact-app-staging` |

---

➡️ **Next**: back to the [Module 8 README](../README.md), then Green Belt.
