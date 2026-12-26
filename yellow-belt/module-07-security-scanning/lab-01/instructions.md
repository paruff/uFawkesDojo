# Lab 01: Make Security Findings Stop the Pipeline

**Module**: Yellow Belt, Module 7: Security Scanning and Quality Gates
**Estimated Time**: 50 minutes (a guess until learners have timed it), plus image downloads the first time
**Difficulty**: Intermediate (Modules 5 and 6 done)
**Runs against**: [uFawkesPipe v3.1.1](https://github.com/uFawkes/uFawkesPipe/releases/tag/v3.1.1) and [uFawkesDevX v1.5.0](https://github.com/uFawkes/uFawkesDevX/releases/tag/v1.5.0)

You'll give an app three security problems, one at a time: a library with known holes, a
password in the code, and risky code. Each time the pipeline stops, you find out why, and you
decide what to do. The three need three different answers.

In Module 5 a Woodpecker server ran your pipeline after each push. Here uFawkesPipe runs the
same kind of pipeline straight on your machine, with no server and no GitHub. It's faster, and
your planted password never leaves your laptop.

---

## Before you start: three questions from earlier modules

Write your answers down without looking back. Ours are at the end.

1. Module 4: production is down after your release. What do you do first?
2. Module 5: which file do you write, and which one is generated from it?
3. Module 6: what makes a golden path more than a template?

---

## Step 1: Get the tools (5 minutes)

You need Docker, Git, `make`, `jq`, `cookiecutter` and Python 3 with PyYAML, as in Module 5.

This lab needs a newer uFawkesPipe than Modules 5 and 6, so it gets its own folder and your
other one stays as it is:

```bash
cd ~/dojo-labs
git -c advice.detachedHead=false clone -q --branch v3.1.1 --depth 1 https://github.com/uFawkes/uFawkesPipe.git uFawkesPipe-3.1.1
python3 -c "import yaml" && echo "PyYAML is there"
```

If `~/dojo-labs/uFawkesDevX` is gone, get it back:
`git clone --branch v1.5.0 --depth 1 https://github.com/uFawkes/uFawkesDevX.git ~/dojo-labs/uFawkesDevX`

---

## Step 2: A pipeline with one security gate (5 minutes)

Make an app, and keep what the tools write out of Git:

```bash
cd ~/dojo-labs/uFawkesDevX
cookiecutter templates/python-flask-app --no-input \
  project_name="My Secure App" project_slug="my-secure-app"
cd my-secure-app
printf '%s\n' artifacts/ __pycache__/ .pytest_cache/ .ruff_cache/ > .gitignore
```

In `.fawkespipe.yml`, replace everything from `stages:` down with this. The last three lines
are the security gate:

```yaml
stages:
  lint:
    enabled: true
    commands:
      - language: python
        cmd: pip install -q ruff==0.17.8 && ruff check .
  test:
    enabled: true
    commands:
      - language: python
        cmd: pip install -q -r requirements.txt pytest && python -m pytest -q
  dependency_scan:
    enabled: true
    tools: [trivy]
```

Now a short command that generates the pipeline from your contract and runs it. You'll use it
in every step, so stay in this terminal:

```bash
export PIPE=~/dojo-labs/uFawkesPipe-3.1.1
export APP=~/dojo-labs/uFawkesDevX/my-secure-app
run() {
  make -s -C "$PIPE" generate-pipeline FILE="$APP/.fawkespipe.yml" OUTPUT="$APP/.woodpecker.yml" \
    && make -s -C "$APP" -f "$PIPE/Makefile" ci-exec
}
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
```

**Expected**: output from `lint`, `dependency-scan` and `test`, then `PIPELINE PASSED`. A few
warnings about a `when` block are normal here.

Save this version:

```bash
git init -q -b main
git add .
git commit -q -m "App with a dependency scan"
```

✅ **Checkpoint**: open `.woodpecker.yml` and find the `dependency-scan` step. Which part of its
command makes a finding stop the pipeline?

---

## Step 3: A library with known holes (10 minutes)

A colleague adds an old version of a popular library:

```bash
echo "requests==2.19.0" >> requirements.txt
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
```

**Expected**: `PIPELINE STOPPED`. The log says that `dependency-scan` failed, but not why. The
reasons are in a report:

```bash
jq -r '.Results[]?.Vulnerabilities[]? | [.Severity, .PkgName, .VulnerabilityID, .FixedVersion] | @tsv' \
  artifacts/security/trivy-repo.json
```

**Expected**: one line for each known hole, with how serious it is and the version that fixes
it. New holes are found all the time, so your list may be longer than ours.

**Your turn**: change the version in `requirements.txt` to one that fixes every line in that
list, then run the pipeline until it passes. If one version fixes one hole, is it enough?

```bash
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
git commit -q -am "Add requests"
```

✅ **Checkpoint**: `PIPELINE PASSED`, and you chose the version from the report.
**The answer to a known hole is usually: upgrade.**

---

## Step 4: A password in the code (10 minutes)

Now plant a fake cloud key. This command puts it together from pieces, so that this page holds
nothing that looks like a key:

```bash
python3 - <<'PY'
key = "AKIA" + "IOSFODNN7REALKEY"
open("src/config.py", "w").write(f'AWS_ACCESS_KEY_ID = "{key}"\n')
PY
git add src/config.py
git commit -q -m "Add settings"
```

**Predict**: you never set up a password scanner. Will the pipeline notice?

```bash
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
jq -r '.Results[]? | .Target as $file | .Secrets[]? | [.Severity, $file, .StartLine, .Title] | @tsv' \
  artifacts/security/trivy-repo.json
```

**Expected**: `PIPELINE STOPPED`, and one line that names the file. The same scan looks for
passwords and keys too.

Remove it, and run again:

```bash
git rm -q src/config.py
git commit -q -m "Remove settings"
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
```

The pipeline passes. **Predict**: is the key gone?

```bash
git log -p --all -- src/config.py | grep "AWS_ACCESS_KEY_ID"
```

It isn't. Anyone who can read the repository can read the old commit. On a public repository,
assume that someone already has.

✅ **Checkpoint**: write one sentence. The pipeline is green again, so why aren't you done?
**The answer to a leaked key is: replace it with a new one, and switch the old one off.**

---

## Step 5: Risky code (10 minutes)

The scan so far looks at libraries and passwords, not at what your own code does. Add Bandit,
which knows risky patterns in Python. In `.fawkespipe.yml`, change the `lint` command to:

```yaml
        cmd: pip install -q ruff==0.17.8 bandit==1.9.4 && ruff check . && bandit -q -r src --severity-level medium
```

```bash
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
```

**Expected**: `PIPELINE STOPPED`, with `B104` in the log. Bandit points at the last line of
`src/app.py`: the app listens on every network interface. The template came like that.

Is it a problem? In a container, the app **has** to listen like this, or nobody could reach it.
So you accept this one, and write down why, where the next reader will see it. At the end of
that last line, after the brackets, add:

```text
  # nosec B104 - runs in a container, which has to listen on all interfaces
```

```bash
run && echo "PIPELINE PASSED" || echo "PIPELINE STOPPED"
git commit -q -am "Scan our own code, and accept one finding with a reason"
```

✅ **Checkpoint**: `PIPELINE PASSED`.
**Sometimes the answer is: accept it, with a reason.** The reason is for people. Without one,
nobody can tell a decision from a shortcut.

---

## Step 6: On your own (5 minutes)

A colleague wants a page that checks whether another machine answers. Put this into
`src/app.py`, above the last `if`, and add `import subprocess` at the top and `request` to the
Flask import:

```python
@app.route("/ping")
def ping():
    host = request.args.get("host", "localhost")
    command = f"ping -c 1 {host}"
    result = subprocess.run(
        command, shell=True, check=False, capture_output=True, text=True
    )
    return jsonify(output=result.stdout)
```

**Before you run it**: which of the three answers will this one need? What could a visitor type
as `host` to make your server do something else?

Run the pipeline, read what it says, and make it pass without `nosec`. Then commit.

If you're stuck, look up `subprocess.run` with a list instead of one string.

---

## Step 7: What this pipeline doesn't see (5 minutes)

Your app will run in an image, and most of what's in an image isn't yours. Build it, and scan
it by hand. The first scan counts every hole that is serious, the second only those with a fix:

```bash
docker build -q -t my-secure-app:lab .
scan() {
  docker run --rm -v /var/run/docker.sock:/var/run/docker.sock aquasec/trivy:0.74.0 \
    image --quiet --scanners vuln --severity HIGH,CRITICAL --format json "$@" my-secure-app:lab \
    | jq '[.Results[]?.Vulnerabilities[]?] | length'
}
echo "serious holes in the image: $(scan)"
echo "with a fix you could take:  $(scan --ignore-unfixed)"
```

**Expected**: two numbers. They change from week to week. On 2026-12-26 we got 53 and 0: many
serious holes, all in the system the image is built on, and none that anyone could fix yet.

**Think about it before you go on**: if the pipeline stopped on every one of the first number,
what would your team do after a week? What rule would you use instead?

---

## Step 8: Check your work

From your uFawkesDojo checkout:

```bash
bash yellow-belt/module-07-security-scanning/lab-01/validate.sh
```

It takes a few minutes, because it runs your pipeline twice: once as it is, and once on a copy
with a bad library, to see your gate stop it.

**Expected**: `Passed : 6`, `Failed : 0`. Each line that fails says what to do next.

---

## Think about it

Write a few sentences. No script checks them.

1. You gave three answers in this lab: upgrade, replace, accept. How do you tell which one a
   finding needs?
2. Your team accepts a finding today. What would make you look at it again?
3. All scans pass. A colleague says "so it's secure". What do you answer?

**Compare with ours, after you've written yours:**

1. Ask whether it can hurt you where the app runs, and what makes it go away. A known hole goes
   away with a new version. A leaked key stays known until it stops working. A finding that
   can't hurt you there can be accepted, with the reason next to it.
2. A date. Or a change that makes the reason untrue, such as running the app outside a
   container.
3. The scans know patterns and published holes. They don't know who should be allowed to do
   what in your app, and they can't find what nobody has published yet.

**Answers to the first three questions**: 1. Deploy the last version that worked. 2. You write
`.fawkespipe.yml`, and `.woodpecker.yml` is generated. 3. It's supported and kept up to date,
and it comes with the pipeline and checks around the code.

---

## Clean up

Containers wrote some of the files, so on Linux they belong to the root user. This removes the
app the same way:

```bash
docker run --rm -v ~/dojo-labs/uFawkesDevX:/labs busybox:1.36.1 rm -rf /labs/my-secure-app
docker image rm my-secure-app:lab
```

Keep `uFawkesPipe-3.1.1` if you want to try `make ci-exec` on something of your own.

---

## Troubleshooting

| Problem | Cause | Fix |
| --- | --- | --- |
| `run: command not found`, or `APP` is empty | You opened a new terminal | Run the block with `run()` in Step 2 again, then `cd "$APP"` |
| `ModuleNotFoundError: No module named 'yaml'` | Python has no PyYAML | Install it the way your system does, for example `sudo apt install python3-yaml`, or `python3 -m pip install pyyaml` in a virtual environment |
| `PIPELINE STOPPED` in Step 2 | The scan found something new in the untouched app | Read the report with the command from Step 3. Upgrade what it names, and [tell us](https://github.com/uFawkes/uFawkesDojo/issues) |
| `dependency-scan` still fails after you upgraded | Another hole needs a newer version, or a key is still in a file | Read the report again, with both commands |
| `permission denied` on `docker.sock` | Your user can't use Docker | Check that `docker ps` works without `sudo` |
| The first run is slow | It downloads images and the list of known holes | Later runs are faster |
| `already exists` in Step 1 or 2 | You did this lab before | Do **Clean up**, or skip the clone |

---

➡️ **Next**: back to the [Module 7 README](../README.md), then Module 8.
