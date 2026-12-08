---
format:
  revealjs:
    slide-level: 2
    embed-resources: true
    slide-number: true
---


## Introduction to the Smithsonian Hydra HPC {.center}

**Onboarding for new users**

Documentation: <https://computing.si.edu/hydra/>

::: {.notes}
Welcome to Hydra, the Smithsonian's high performance computing cluster. Every new Hydra user is asked to go through this introduction before running their first job. It covers what Hydra is, how to log in, where to keep your files, how to run work, the usage policies you agree to by using the cluster, and where to get help.
:::

## What you will learn

By the end of this introduction you should know:

1. What Hydra is and how its parts fit together
2. How to log in and manage your password
3. Where to keep your files, and what gets deleted
4. How to submit, monitor and right-size a job
5. How to work responsibly on a shared cluster
6. Where to get help

::: {.notes}
By the end of this introduction you should know what Hydra is and how its parts fit together, how to log in, where to keep your files, how to submit and monitor a job, how to work responsibly on a shared cluster, and where to get help when something goes wrong.
:::

## The documentation site

All of today's material, and much more, is at **<https://computing.si.edu/hydra/>**

* **Getting Started**: account, login, quick start
* **Running Jobs**: queues, memory, arrays, parallel jobs, warning emails
* **Interactive Use**: `qrsh`, Jupyter, VS Code, RStudio
* **Storage**, **Software**, **Data Transfer**, **Policies & Support**

Planned maintenance and outages are announced in the banner on every page.

::: {.notes}
Everything in this introduction, and much more, is on the Hydra documentation site at computing dot s i dot e d u slash hydra. It is organized into Getting Started, Running Jobs, Interactive Use, Storage, Software, Data Transfer, and Policies and Support. Planned maintenance and outages are announced in a banner at the top of every page, so it is a good place to check first if something seems wrong.
:::

# Hydra at a glance

::: {.notes}
Let's start with what Hydra is.
:::

## Hydra (SI/HPC)

![Hydra's compute nodes at the Ashburn data center](images/hydra-overview.jpg){height="480"}

::: {.notes}
Hydra is the Smithsonian Institution's shared high performance computing cluster. It lives in a data center in Ashburn, Virginia, and is used by hundreds of researchers across the Institution.
:::

## How is a cluster different from your laptop?

![](images/hydra-architecture.svg){width="90%" fig-align="center"}

You log in to a **login node**, and the **scheduler** runs your work on the **compute nodes**.

::: {.notes}
A cluster is many computers working together. You never run your analysis on the machine you log in to. Instead, you log in to one of two login nodes, and from there you hand your work to the scheduler, which runs on the head node. The scheduler finds space for it on one of the compute nodes. All of the nodes share the same storage, so files you create on the login node are visible to your jobs on the compute nodes.
:::

## Hydra by the numbers

| | |
|---|---|
| Compute nodes | **74** |
| CPU cores | **5,840** (20 to 192 per node) |
| Memory | **49 TB** total (128 GB to 3 TB per node) |
| GPUs | **8** (4 × NVIDIA L40S, 4 × NVIDIA GV100) |
| Storage | ~575 TB NetApp, ~3.2 PB GPFS, ~2.6 PB NAS |
| Network | 10 Gb Ethernet + 100 Gb InfiniBand |
| OS | Rocky Linux 8.10 |

::: {.notes}
Hydra has 74 compute nodes with a total of 5,840 CPU cores and 49 terabytes of memory. Individual nodes range from 20 to 192 cores and from 128 gigabytes to 3 terabytes of memory. There are 8 GPUs across three nodes. Storage adds up to several petabytes, and the nodes are connected by both Ethernet and a fast InfiniBand network.
:::

## Three kinds of node {.smaller}

| Node | What it is for |
|---|---|
| **Login** (`hydra-login01`, `hydra-login02`) | Editing files, compiling, short tests, transferring data, submitting and monitoring jobs |
| **Head** (`hydra-7`) | Runs the scheduler. **Never log in to it.** |
| **Compute** (`compute-NN-MM`) | Where your jobs run. Reached **only** through the scheduler. |

::: {.callout-important}
The login nodes are shared by everyone who is logged in. Processes that compute on them are slowed, then killed.
:::

::: {.notes}
There are three kinds of node. The two login nodes are where you edit files, compile code, run short tests, transfer data, and submit and monitor jobs. Either one is fine. The head node runs the scheduler, and you should never log in to it. The compute nodes are where your jobs actually run, and you reach them only through the scheduler. Because everyone shares the login nodes, any process that does heavy computing on them is automatically slowed down and then killed.
:::

# Getting on to Hydra

::: {.notes}
Now let's look at getting an account and logging in.
:::

## Your Hydra account

* Request it through the **HPC Account Request** in the SI Service Portal (Accounts & Access)
  * Needs your unit, your supervisor's approval, and a sentence on what you plan to run
* Your Hydra username and password are **separate** from your SI, CfA and VPN accounts
  * Changing your SI password does not change your Hydra password
* Accounts for temporary appointments (students, postdocs, fellows, contractors) are **renewed yearly**

::: {.notes}
Anyone with an active Smithsonian network account can request a Hydra account through the HPC Account Request form in the SI Service Portal. Your supervisor approves the request. Keep in mind that your Hydra username and password are completely separate from your Smithsonian, CfA and VPN accounts, so changing one does not change the other. Accounts for temporary appointments such as students, postdocs, fellows and contractors are renewed once a year.
:::

## Where you can connect from

The login nodes accept connections **only** from:

* a computer on the **Smithsonian network**
* a computer on the **SI VPN** (request VPN access in the SI Service Portal)
* the web terminal on **telework.si.edu**, which works from anywhere

Telework gives you a terminal in a browser. Most people who work off site also want the VPN for a full `ssh` connection.

::: {.notes}
For security, the login nodes only accept connections from three places: a computer on the Smithsonian network, a computer on the SI VPN, or the web terminal at telework dot s i dot e d u. Telework works from anywhere, but it gives you a terminal in a browser rather than a full ssh connection, so if you work off site regularly you will probably want VPN access too. You can request it through the SI Service Portal.
:::

## Logging in

**macOS, Linux, Windows 10/11** (Terminal, PowerShell or Command Prompt):

```bash
ssh USERNAME@hydra-login01.si.edu
```

**Web browser**: telework.si.edu → *IT Tools* → *Hydra* → *Web SSH terminal (WeTTY)*

You are in when the prompt reads `[USERNAME@hydra-login01 ~]$`

::: {.callout-warning}
**Three failed logins lock the account for 15 minutes.** Retrying during the lockout restarts the clock.
:::

::: {.notes}
On a Mac, Linux, or a recent Windows computer, open a terminal and type ssh, your username, at hydra dash login zero one dot s i dot e d u. The first time you connect you will be asked to confirm the host key, so type yes. Your password is not shown as you type it. From a browser, sign in to telework, open IT Tools, choose Hydra, and pick one of the web SSH terminal links. Be careful with your password: three failed logins lock your account for fifteen minutes, and retrying during the lockout restarts the clock.
:::

## Passwords

* Set your first password from the link in your welcome email
* Passwords last **180 days**; Hydra emails you before they expire
* Change it with `passwd` on a login node, or at <https://hydra.si.edu/ssp/>
* Forgotten or expired (< 14 days)? Reset it on the self-service page
* Expired **more than 14 days**? Email **SI-HPC-Admin@si.edu**

Requirements: at least 12 characters, with a digit, an upper-case letter, a lower-case letter and a special character.

::: {.notes}
You set your first password from the link in your welcome email. Passwords are valid for 180 days, and Hydra will email you before yours expires. You can change it with the passwd command on a login node or on the self-service password page. That page can also reset a password you have forgotten, or one that expired less than two weeks ago. After fourteen days the account locks, and you will need to email S I H P C Admin to unlock it.
:::

# Where your files go

::: {.notes}
Next, let's talk about storage, and in particular what gets deleted automatically.
:::

## Storage at a glance {.smaller}

| Partition | Quota | Snapshots | Scrubbed? | Use it for |
|---|---|---|---|---|
| `/home` | 350 GB | 4 weeks | No | Scripts, job files, config |
| `/data/public` | 4.3 TB | 2 weeks | No | Final results |
| `/scratch/public` | 14 TB | **None** | **Yes, 180 days** | Job data (fastest) |

* Your directories are under a group, e.g. `/scratch/genomics/USERNAME` (your welcome email says which)
* **Run your jobs from `/scratch`**, not `/home`
* Check your usage with `quota+`

::: {.notes}
Hydra has three public storage areas. Your home directory is small, about 350 gigabytes, and is for scripts, job files and configuration, not data. The data partition is for final results and small important files. The scratch partition is the big, fast one, and it is where your jobs should read and write their data. Your directories are under a group directory, such as scratch slash genomics slash your username, and your welcome email tells you which group is yours. You can check how much space you are using at any time with the quota plus command.
:::

## /scratch is not permanent

::: {.callout-caution}
Files on `/scratch/public` older than **180 days are scrubbed every week**, and `/scratch` has **no snapshots and no backup**.
:::

* You get an email when files are scrubbed; we can restore them for **about ten days**
* `module load tools/scrubber` then `find-scrub` shows what is about to go
* Move results to `/data` or off Hydra when an analysis is done
* **None** of Hydra's storage is archival. Keep a copy of anything you cannot afford to lose elsewhere.

::: {.notes}
This is the most important thing to remember about storage. Every week, files on scratch that are older than 180 days are deleted. Scratch has no snapshots and no backup, so a file you delete there yourself is gone for good. You will get an email when files are scrubbed, and we can restore them for about ten days afterwards. The find scrub tool shows you what is about to be removed. When an analysis is finished, move the results to the data partition or off Hydra. And remember that none of Hydra's storage is meant to be an archive, so keep a copy of anything important somewhere else.
:::

## Moving data on and off Hydra {.smaller}

| Method | Best for |
|---|---|
| `scp`, `rsync`, `sftp`, FileZilla, WinSCP | Up to a few tens of GB between your computer and Hydra |
| **Globus** (app.globus.org) | Large transfers, transfers between institutions, transfers that keep going after you close your laptop |
| `rclone` | Cloud storage: Dropbox, Google Drive, S3 |

* Always copy **to `/scratch` or `/data`**, never to `/home` or `/tmp`
* Transfers *to* Hydra start from the SI network or VPN

::: {.notes}
There are three ways to move data. For files up to a few tens of gigabytes between your computer and Hydra, use scp, rsync, or a graphical client such as FileZilla or WinSCP. For large transfers, or transfers from another institution, use Globus, which keeps going even after you close your laptop. For cloud storage such as Google Drive or Dropbox, use rclone. Whatever you use, copy your data to scratch or data, not to your home directory.
:::

# Running work on Hydra

::: {.notes}
Now for the heart of it: how to run your work on the compute nodes.
:::

## The scheduler: Grid Engine

* Every computation on Hydra runs as a **job**: a shell script plus a request for CPUs, memory and time
* You submit it with **`qsub`**, the scheduler gives it a **job ID** and puts it in a **queue**
* It starts when the resources are free **and** you are under your per-user limits
* It runs in batch mode on a node the scheduler picks; output goes to a file
* If it goes over its memory or time limits, **the scheduler kills it**

Know Slurm? Hydra uses `qsub`/`qstat`/`qdel`, not `sbatch`/`squeue`/`scancel`. The docs have a full translation table.

::: {.notes}
Hydra uses a scheduler called Grid Engine. Every computation is a job: a shell script together with a request for the CPUs, memory and time it needs. You submit the job with qsub. The scheduler gives it a job ID, puts it in a queue, and starts it on a compute node once the resources are free and you are under your per-user limits. The job runs without a terminal, so its output goes to a file. If it uses more memory or time than it asked for, the scheduler kills it. If you have used Slurm at another institution, note that the commands are different. The documentation has a table translating between the two.
:::

## Anatomy of a job file {.smaller}

```bash
#!/bin/sh
#$ -S /bin/sh
#$ -l mres=2G,h_data=2G,h_vmem=2G
#$ -cwd
#$ -j y
#$ -N hello
#$ -o hello.log
#
echo + `date` job $JOB_NAME started in $QUEUE with jobID=$JOB_ID on $HOSTNAME
sleep 30
echo = `date` job $JOB_NAME done
```

* Lines starting with `#$` are **options for the scheduler**; the rest is your script
* `-cwd` runs the job in the directory you submit from. **Without it, output lands in your home directory.**
* No `-q` line → the default queue, `sThC.q`: 1 CPU, 8 GB, 7 hours of CPU time

::: {.notes}
Here is a complete job file. Lines that start with hash dollar are options for the scheduler, and everything else is an ordinary shell script. This job reserves two gigabytes of memory, runs in the current directory, merges its error output into its regular output, and names the job and its log file. The two echo lines record when and where the job ran, and we recommend keeping them in every job file. A common surprise: without dash c w d, the job runs in your home directory and writes its output there. With no queue specified, the job goes to the default queue, which gives it one CPU, eight gigabytes of memory, and seven hours of CPU time.
:::

## Don't want to write it by hand?

The **QSub Generator** builds a job file from a web form:

<https://hydra.si.edu/tools/QSubGen/>

* Pick CPU time, memory, CPUs and modules; paste in your commands
* Hover the **?** icons to learn what each option does
* SI network, VPN or telework; Chrome or Firefox

Tested examples to copy: `~hpc/examples` on Hydra

::: {.notes}
If you would rather not write job files by hand, use the QSub Generator. It is a web form where you choose the CPU time, memory, number of CPUs and software modules your job needs, paste in your commands, and it writes the job file for you. It's also a good way to learn what each option means. You can also copy complete, tested example jobs from the h p c examples directory on Hydra.
:::

## Submit, check, read {.smaller}

```bash
$ qsub hello.job
Your job 15497588 ("hello") has been submitted

$ qstat
job-ID   prior   name   user     state submit/start at     queue
15497588 0.50500 hello  USERNAME r     09/30/2026 18:48:14 sThC.q@compute-93-02

$ cat hello.log
```

| State | Meaning |
|---|---|
| `qw` | Queued, waiting |
| `r` | Running |
| `hqw` | Held, waiting on another job |
| `Eqw` | **Error**: will never run; check with `qstat -explain E -j JOBID` |

When a job is finished, it disappears from `qstat`. You can log out while it runs.

::: {.notes}
Submit the job with qsub, and the scheduler replies with the job ID. Keep that number, because every other command uses it, and we will ask for it if you write to us about a job. Check on it with qstat. Q W means queued and waiting, R means running, and E Q W means there is an error and the job will never start. A job with a mistake in its job file usually fails within seconds, so check qstat right after submitting. When the job finishes it disappears from qstat, and you can read its log file. You can log out while jobs run; they keep going without you.
:::

## Choosing a queue {.smaller}

| Time class | CPU time per CPU | Elapsed time |
|---|---|---|
| **s**hort | 7 hours | 14 hours |
| **m**edium | 6 days | 12 days |
| **l**ong | 30 days | 60 days |
| **u**nlimited | none (`-l lopri`) | none |

| Queue family | For | Add |
|---|---|---|
| `sThC.q` `mThC.q` `lThC.q` `uThC.q` | Up to 8 GB per CPU; MPI | (default) |
| `sThM.q` `mThM.q` `lThM.q` `uThM.q` | 8 to 450 GB per CPU | `-l himem` |
| `sTgpu.q` `mTgpu.q` `lTgpu.q` | GPU jobs | `-l gpu,ngpus=N` |

The scheduler picks a queue from your request, or name one with `-q mThC.q`.

::: {.notes}
Queues are named by time class and by type. The first letter is the time class: short, medium, long or unlimited. The middle part says whether it is a high CPU, high memory, or GPU queue. High CPU queues allow up to eight gigabytes per CPU. If you need more memory than that, use a high memory queue and add dash l himem. GPU jobs need dash l gpu and the number of GPUs. You can name a queue directly with dash q, or let the scheduler choose one based on the CPU time you request.
:::

## Reserving memory

```bash
#$ -l mres=8G,h_data=8G,h_vmem=8G           # serial job: 8 GB
#$ -pe mthread 4
#$ -l mres=32G,h_data=8G,h_vmem=8G          # 4 CPUs × 8 GB = 32 GB total
```

* Up to 2 GB per CPU needs no reservation; above that, set all three
* `mres` is the **job total**; `h_data` and `h_vmem` are **per CPU**
* More than 8 GB per CPU? Add `himem`
* Always write a unit: `h_vmem=5` means **5 bytes**

::: {.notes}
If your job needs more than two gigabytes per CPU, reserve the memory. You set three values. M res is the total for the whole job, while h data and h v mem are per CPU, so for a four CPU job with eight gigabytes each, m res is thirty two gigabytes. If you need more than eight gigabytes per CPU, add himem to use a high memory queue. And always include a unit: a memory value without one is in bytes, and the job will die immediately.
:::

## Using more than one CPU {.smaller}

* A program uses multiple CPUs only if it is written to: check its documentation
* **Threaded** (one node): `-pe mthread N`
* **MPI** (across nodes): `-pe orte N` or `-pe mpich N`, high-CPU queues only
* **Many independent runs**: use a job array (next slide)

::: {.callout-important}
`-pe` only reserves CPUs. Tell your program to use them with **`$NSLOTS`**:

```bash
#$ -pe mthread 8
my_program --threads $NSLOTS
```
:::

Many tools (and NumPy, R, Java) grab **every CPU on the node** unless told otherwise.

::: {.notes}
Some software can split its work across CPUs. Threaded programs run on several CPUs on one node, and you request them with dash p e m thread and a number. MPI programs can spread across nodes. But requesting CPUs does not make your program use them. You also have to tell the program how many to use, and the safe way is the NSLOTS variable, which the scheduler sets to the number of CPUs you were given. This matters a lot, because many tools, including NumPy and R, will grab every CPU on the node unless you tell them otherwise, which slows down everyone else's jobs.
:::

## Many similar runs: job arrays

```bash
#$ -t 1-1000 -tc 100
#$ -o model.$TASK_ID.log
./model --input input.$SGE_TASK_ID
```

* One job file, one `qsub`, one job ID, up to **10,000 tasks**
* `$SGE_TASK_ID` is different in each task; `-tc` caps how many run at once
* An array counts as **one job** against the 2,500-queued-jobs limit
* Group very short tasks (minutes) into fewer, longer ones

::: {.notes}
If you need to run the same analysis on many inputs, don't write a loop of qsub commands. Use a job array. You submit one job file once, and the scheduler runs it as many tasks, each with a different task ID that your script can use to pick its input. An array can have up to ten thousand tasks, and it counts as a single job against your limit. If each task only takes a few minutes, group several into one task, because starting a job has overhead.
:::

## Monitor and right-size your jobs {.smaller}

| Command | Shows |
|---|---|
| `qstat -j JOBID` | Why a waiting job hasn't started (bottom lines) |
| `qstat+ +r%` | How much of its requested CPU a running job uses |
| `qacct -j JOBID` | What a finished job actually used |
| `qdel JOBID` | Deletes a job |
| `qquota -u $USER` | Your usage against the per-user limits |

After every **new kind** of job, compare `qacct`'s `maxvmem` and `cpu` to what you requested, and adjust the next ones.

Cluster status page: <https://hydra.si.edu/tools/status/>

::: {.notes}
A few commands will help you keep an eye on your jobs. Q stat dash j explains why a job is still waiting. Q stat plus with plus r percent shows how much of the CPU you asked for a running job actually uses. After a job finishes, q acct shows what it really used, including its peak memory. Use that to adjust your requests for the next jobs, so you're not holding back resources nobody can use. Q del deletes a job. The cluster status page shows the same information as graphs, along with how busy each queue is.
:::

## Interactive sessions

Need a shell for more than a few minutes? Get one **on a compute node**:

```bash
qrsh                    # 1 CPU, 8 GB
qrsh -pe mthread 4      # 4 CPUs, 32 GB
qrsh -l gpu,ngpus=1     # with a GPU
```

* Limits: 48 hours elapsed, 12 hours CPU per slot
* Use it for compiling, testing, `conda install`, `tar`/`gzip`
* **Jupyter** and **VS Code** run in a `qrsh` session over an `ssh` tunnel
* **RStudio server**: <https://galaxy.si.edu/R4> (no tunnel needed)

::: {.notes}
Sometimes you need to work interactively, for example to compile code, test a command before putting it in a job, or install software with conda. Do that on a compute node, not a login node, by running q r s h. It gives you a shell on a compute node for up to forty eight hours. You can ask for more CPUs or a GPU the same way as in a job. Jupyter and VS Code can run inside a q r s h session and connect to your browser over an ssh tunnel, and there is a dedicated RStudio server that you can open directly in your browser.
:::

## Finding software

Installed software is provided as **modules**:

```bash
module -t avail 2>&1 | grep -i samtools    # search
module help bio/samtools                   # how to use it on Hydra
module load bio/samtools                   # load the default version
```

* Put `module load` lines **in your job file**; jobs don't inherit your login session
* Anything else: install it yourself with **conda/mamba**, run under `qrsh`
* Need licensed software or a shared database? Email SI-HPC@si.edu

::: {.notes}
Most software on Hydra is installed as modules. Search for a package with module avail and grep, read how to run it with module help, and put it on your path with module load. Remember to put the module load lines inside your job file, because jobs don't inherit the modules you loaded at the login prompt. For anything that isn't installed, you can install it yourself into your own space with conda or mamba. Run the install inside a q r s h session, because conda's solving step uses a lot of CPU and will get killed on a login node.
:::

# Being a good Hydra citizen

::: {.notes}
Hydra is shared by hundreds of people. This section covers what we ask of everyone so the cluster keeps working for all of us.
:::

## Rules for a shared cluster {.smaller}

1. **Don't compute on the login nodes.** Use `qsub` or `qrsh`.
2. **Request every CPU your program uses**, and pass `$NSLOTS` to it.
3. **Reserve the memory you use, and no more.** Unused reservations block others.
4. **Start small.** Run one job, check it with `qacct`, then scale up.
5. **Don't submit thousands of tiny jobs.** Use arrays and group short tasks.
6. **Give concurrent jobs distinct names and output files.**
7. **Checkpoint long jobs.** Nodes crash, and limits are enforced.
8. **Treat the disks as working space**, not an archive.

> If you wonder whether something is OK, ask: *would the cluster still work if dozens of people did this at once?*

::: {.notes}
Here are the rules for a shared cluster. Don't compute on the login nodes. Request every CPU your program uses, and tell it how many it has. Reserve the memory you need and no more, because unused reservations block other people's jobs. Start small: run one job, check what it used, then scale up. Don't flood the scheduler with thousands of tiny jobs. Give jobs that run at the same time different output files. Save checkpoints in long jobs. And treat the disks as working space, not an archive. If you are ever unsure, ask yourself whether the cluster would still work if dozens of people did the same thing at once.
:::

## Automated warning emails {.smaller}

| You'll get an email if… | Threshold |
|---|---|
| A process on a login node runs hot | > 45% CPU for 20 min (slowed); > 85% CPU or 55% memory (killed) |
| Your job is **inefficient** | Uses < 33% of the CPUs it requested |
| Your job is **oversubscribed** | Uses > 133% of the CPUs it requested |
| Your job is **"hosed"** | < 10% efficiency after 36 hours |
| You **over-reserved memory** | Reserved > 2.5× what it uses (high-memory queues) |
| A disk or your quota is nearly full | > 95% |

* Hosed or oversubscribed? **Reply to SI-HPC-Admin@si.edu within 24 hours**
* When the cluster is busy, inefficient and oversubscribed jobs **are killed**

::: {.notes}
Automated checks watch the cluster and email you when something you own is outside the limits. You'll hear from us if a process on a login node uses too much CPU, if a job uses much less or much more CPU than it requested, if a job has been running for over a day and a half while doing almost nothing, if you reserved far more memory than a job uses, or if you're close to filling a quota. If you get a warning about a hosed or oversubscribed job, please reply within twenty four hours so we can decide together what to do. When the cluster is busy, inefficient and oversubscribed jobs are killed.
:::

## Read your Hydra email

We use email for warnings, scrubbing notices, account expiry and announcements.

* It goes to the address in **`~/.forward`** on Hydra (your SI address by default)
* To change it:

```bash
echo you@si.edu > ~/.forward
```

* Ignoring warnings is not an option: **jobs that are not corrected are killed**

::: {.notes}
We communicate by email, and we expect you to read it. Warnings about your jobs, notices about files being scrubbed, account expiry reminders, and announcements of changes all go to the address in the dot forward file in your Hydra home directory. We set it to your Smithsonian address when we create your account. If you'd rather receive mail elsewhere, put a single address in that file. Please don't ignore warnings, because jobs that aren't corrected get killed.
:::

## Usage policies {.smaller}

By using Hydra you agree to its [usage policies](https://computing.si.edu/hydra/):

* Hydra is an official SI system: **SD-931** applies and there is no expectation of privacy
* **Never share your credentials.** Nobody logs in as you, and you log in as nobody else.
* **Don't borrow disk space** by storing your data under someone else's account
* Data in an expired account is subject to deletion after **30 days**
* Leaving SI? Save your data or hand it to your supervisor before you go

::: {.notes}
By using Hydra you agree to its usage policies. Hydra is an official Smithsonian system, so the Institution's computer use directive, S D 931, applies, and you have no expectation of privacy. Two things can cost you your account: sharing your login with anyone, and storing your data under someone else's account to get around your quota. If you need more space, just ask us. When an account expires, its data can be deleted after thirty days, so if you are leaving the Smithsonian, save your data or hand it over to your supervisor before you go.
:::

# Getting help

::: {.notes}
Finally, here's how to get help.
:::

## Getting help {.smaller}

**Email SI-HPC@si.edu**, and include:

* your Hydra username
* the **job ID**
* the full command or job file, and the **exact** error message
* what you expected to happen

**SI-HPC-Admin@si.edu** is only for replies to *hosed/oversubscribed* warnings and for unlocking accounts expired > 14 days.

Support is not anyone's full-time job. We answer as quickly as we can, and we ask that you be patient and respectful.

::: {.notes}
For questions and problems, email S I H P C at s i dot e d u. To help us help you quickly, include your Hydra username, the job ID, the command or job file you ran, the exact error message, and what you expected to happen. The admin address is only for replying to warnings about hosed or oversubscribed jobs and for unlocking accounts whose passwords expired more than two weeks ago. Hydra support is nobody's full-time job, so we appreciate your patience, and we will do our best to help you get your science done.
:::

## Training and community

* **Introduction to Hydra workshop**: hoping to launch every quarter, announced on the **HPCC-L** mailing list
* Want a topic or a session for your group? Email SI-HPC@si.edu

::: {.notes}
We plan to run an introductory hands-on workshop every quarter, announced on the H P C C L mailing list, plus advanced workshops on topics like job arrays, shell scripting, installing software and conda. Their materials are online. If you'd like a workshop on another topic or a session for your group, let us know. Our workshops follow the Carpentries code of conduct.
:::

## Cite Hydra

If Hydra contributes to a paper, poster or presentation, please cite it:

> Smithsonian Institution High Performance Computing Cluster. Smithsonian Institution. <https://doi.org/10.25572/SIHPC>

and email us the reference. Citations are how we justify resources for the cluster.

::: {.notes}
If Hydra contributes to a paper, a poster, or a presentation, please cite it using its D O I, and send us the reference. Those citations are how we show what the cluster produces, and they're what we point to when we ask for more resources.
:::

## Your next steps

1. Log in and find your `/scratch` directory
2. Work through the **Quick start** on the docs site: your first job takes 5 minutes
3. Copy an example from `~hpc/examples` that looks like your work
4. Run **one** real job, check it with `qacct -j JOBID`, then scale up
5. Join the next quarterly workshop

**<https://computing.si.edu/hydra/>** · **SI-HPC@si.edu**

::: {.notes}
Here's what to do next. Log in and find your scratch directory. Work through the quick start on the documentation site, which walks you through your first job in about five minutes. Find an example that looks like your own work and copy it. Run one real job, check what it used, and then scale up. And consider joining the next quarterly workshop. Thanks for watching, and welcome to Hydra.
:::

## Cheat sheet {.smaller}

| Task | Command |
|---|---|
| Log in | `ssh USERNAME@hydra-login01.si.edu` |
| Submit a job | `qsub job.file` |
| List your jobs | `qstat` |
| Why is it waiting? | `qstat -j JOBID` |
| What did it use? | `qacct -j JOBID` |
| Delete a job | `qdel JOBID` |
| Interactive shell | `qrsh` |
| Find software | <code>module -t avail 2&gt;&amp;1 &#124; grep -i NAME</code> |
| Load software | `module load NAME` |
| Disk usage | `quota+` |

::: {.notes}
Here is a cheat sheet of the commands we covered today. You'll find all of them, with much more detail, on the documentation site.
:::
