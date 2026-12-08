![Slide 1](../slide_outputs/slide_images/onboarding_1.png)

Welcome to Hydra, the Smithsonian’s high performance computing cluster. Every new Hydra user is asked to go through this introduction before running their first job. It covers what Hydra is, how to log in, where to keep your files, how to run work, the usage policies you agree to by using the cluster, and where to get help.

---

![Slide 2](../slide_outputs/slide_images/onboarding_2.png)

By the end of this introduction you should know what Hydra is and how its parts fit together, how to log in, where to keep your files, how to submit and monitor a job, how to work responsibly on a shared cluster, and where to get help when something goes wrong.

---

![Slide 3](../slide_outputs/slide_images/onboarding_3.png)

Everything in this introduction, and much more, is on the Hydra documentation site at computing dot s i dot e d u slash hydra. It is organized into Getting Started, Running Jobs, Interactive Use, Storage, Software, Data Transfer, and Policies and Support. Planned maintenance and outages are announced in a banner at the top of every page, so it is a good place to check first if something seems wrong.

---

![Slide 4](../slide_outputs/slide_images/onboarding_4.png)

Let’s start with what Hydra is.

---

![Slide 5](../slide_outputs/slide_images/onboarding_5.png)

Hydra is the Smithsonian Institution’s shared high performance computing cluster. It lives in a data center in Ashburn, Virginia, and is used by hundreds of researchers across the Institution.

---

![Slide 6](../slide_outputs/slide_images/onboarding_6.png)

A cluster is many computers working together. You never run your analysis on the machine you log in to. Instead, you log in to one of two login nodes, and from there you hand your work to the scheduler, which runs on the head node. The scheduler finds space for it on one of the compute nodes. All of the nodes share the same storage, so files you create on the login node are visible to your jobs on the compute nodes.

---

![Slide 7](../slide_outputs/slide_images/onboarding_7.png)

Hydra has 74 compute nodes with a total of 5,840 CPU cores and 49 terabytes of memory. Individual nodes range from 20 to 192 cores and from 128 gigabytes to 3 terabytes of memory. There are 8 GPUs across three nodes. Storage adds up to several petabytes, and the nodes are connected by both Ethernet and a fast InfiniBand network.

---

![Slide 8](../slide_outputs/slide_images/onboarding_8.png)

There are three kinds of node. The two login nodes are where you edit files, compile code, run short tests, transfer data, and submit and monitor jobs. Either one is fine. The head node runs the scheduler, and you should never log in to it. The compute nodes are where your jobs actually run, and you reach them only through the scheduler. Because everyone shares the login nodes, any process that does heavy computing on them is automatically slowed down and then killed.

---

![Slide 9](../slide_outputs/slide_images/onboarding_9.png)

Now let’s look at getting an account and logging in.

---

![Slide 10](../slide_outputs/slide_images/onboarding_10.png)

Anyone with an active Smithsonian network account can request a Hydra account through the HPC Account Request form in the SI Service Portal. Your supervisor approves the request. Keep in mind that your Hydra username and password are completely separate from your Smithsonian, CfA and VPN accounts, so changing one does not change the other. Accounts for temporary appointments such as students, postdocs, fellows and contractors are renewed once a year.

---

![Slide 11](../slide_outputs/slide_images/onboarding_11.png)

For security, the login nodes only accept connections from three places: a computer on the Smithsonian network, a computer on the SI VPN, or the web terminal at telework dot s i dot e d u. Telework works from anywhere, but it gives you a terminal in a browser rather than a full ssh connection, so if you work off site regularly you will probably want VPN access too. You can request it through the SI Service Portal.

---

![Slide 12](../slide_outputs/slide_images/onboarding_12.png)

On a Mac, Linux, or a recent Windows computer, open a terminal and type ssh, your username, at hydra dash login zero one dot s i dot e d u. The first time you connect you will be asked to confirm the host key, so type yes. Your password is not shown as you type it. From a browser, sign in to telework, open IT Tools, choose Hydra, and pick one of the web SSH terminal links. Be careful with your password: three failed logins lock your account for fifteen minutes, and retrying during the lockout restarts the clock.

---

![Slide 13](../slide_outputs/slide_images/onboarding_13.png)

You set your first password from the link in your welcome email. Passwords are valid for 180 days, and Hydra will email you before yours expires. You can change it with the passwd command on a login node or on the self-service password page. That page can also reset a password you have forgotten, or one that expired less than two weeks ago. After fourteen days the account locks, and you will need to email S I H P C Admin to unlock it.

---

![Slide 14](../slide_outputs/slide_images/onboarding_14.png)

Next, let’s talk about storage, and in particular what gets deleted automatically.

---

![Slide 15](../slide_outputs/slide_images/onboarding_15.png)

Hydra has three public storage areas. Your home directory is small, about 350 gigabytes, and is for scripts, job files and configuration, not data. The data partition is for final results and small important files. The scratch partition is the big, fast one, and it is where your jobs should read and write their data. Your directories are under a group directory, such as scratch slash genomics slash your username, and your welcome email tells you which group is yours. You can check how much space you are using at any time with the quota plus command.

---

![Slide 16](../slide_outputs/slide_images/onboarding_16.png)

This is the most important thing to remember about storage. Every week, files on scratch that are older than 180 days are deleted. Scratch has no snapshots and no backup, so a file you delete there yourself is gone for good. You will get an email when files are scrubbed, and we can restore them for about ten days afterwards. The find scrub tool shows you what is about to be removed. When an analysis is finished, move the results to the data partition or off Hydra. And remember that none of Hydra’s storage is meant to be an archive, so keep a copy of anything important somewhere else.

---

![Slide 17](../slide_outputs/slide_images/onboarding_17.png)

There are three ways to move data. For files up to a few tens of gigabytes between your computer and Hydra, use scp, rsync, or a graphical client such as FileZilla or WinSCP. For large transfers, or transfers from another institution, use Globus, which keeps going even after you close your laptop. For cloud storage such as Google Drive or Dropbox, use rclone. Whatever you use, copy your data to scratch or data, not to your home directory.

---

![Slide 18](../slide_outputs/slide_images/onboarding_18.png)

Now for the heart of it: how to run your work on the compute nodes.

---

![Slide 19](../slide_outputs/slide_images/onboarding_19.png)

Hydra uses a scheduler called Grid Engine. Every computation is a job: a shell script together with a request for the CPUs, memory and time it needs. You submit the job with qsub. The scheduler gives it a job ID, puts it in a queue, and starts it on a compute node once the resources are free and you are under your per-user limits. The job runs without a terminal, so its output goes to a file. If it uses more memory or time than it asked for, the scheduler kills it. If you have used Slurm at another institution, note that the commands are different. The documentation has a table translating between the two.

---

![Slide 20](../slide_outputs/slide_images/onboarding_20.png)

Here is a complete job file. Lines that start with hash dollar are options for the scheduler, and everything else is an ordinary shell script. This job reserves two gigabytes of memory, runs in the current directory, merges its error output into its regular output, and names the job and its log file. The two echo lines record when and where the job ran, and we recommend keeping them in every job file. A common surprise: without dash c w d, the job runs in your home directory and writes its output there. With no queue specified, the job goes to the default queue, which gives it one CPU, eight gigabytes of memory, and seven hours of CPU time.

---

![Slide 21](../slide_outputs/slide_images/onboarding_21.png)

If you would rather not write job files by hand, use the QSub Generator. It is a web form where you choose the CPU time, memory, number of CPUs and software modules your job needs, paste in your commands, and it writes the job file for you. It’s also a good way to learn what each option means. You can also copy complete, tested example jobs from the h p c examples directory on Hydra.

---

![Slide 22](../slide_outputs/slide_images/onboarding_22.png)

Submit the job with qsub, and the scheduler replies with the job ID. Keep that number, because every other command uses it, and we will ask for it if you write to us about a job. Check on it with qstat. Q W means queued and waiting, R means running, and E Q W means there is an error and the job will never start. A job with a mistake in its job file usually fails within seconds, so check qstat right after submitting. When the job finishes it disappears from qstat, and you can read its log file. You can log out while jobs run; they keep going without you.

---

![Slide 23](../slide_outputs/slide_images/onboarding_23.png)

Queues are named by time class and by type. The first letter is the time class: short, medium, long or unlimited. The middle part says whether it is a high CPU, high memory, or GPU queue. High CPU queues allow up to eight gigabytes per CPU. If you need more memory than that, use a high memory queue and add dash l himem. GPU jobs need dash l gpu and the number of GPUs. You can name a queue directly with dash q, or let the scheduler choose one based on the CPU time you request.

---

![Slide 24](../slide_outputs/slide_images/onboarding_24.png)

If your job needs more than two gigabytes per CPU, reserve the memory. You set three values. M res is the total for the whole job, while h data and h v mem are per CPU, so for a four CPU job with eight gigabytes each, m res is thirty two gigabytes. If you need more than eight gigabytes per CPU, add himem to use a high memory queue. And always include a unit: a memory value without one is in bytes, and the job will die immediately.

---

![Slide 25](../slide_outputs/slide_images/onboarding_25.png)

Some software can split its work across CPUs. Threaded programs run on several CPUs on one node, and you request them with dash p e m thread and a number. MPI programs can spread across nodes. But requesting CPUs does not make your program use them. You also have to tell the program how many to use, and the safe way is the NSLOTS variable, which the scheduler sets to the number of CPUs you were given. This matters a lot, because many tools, including NumPy and R, will grab every CPU on the node unless you tell them otherwise, which slows down everyone else’s jobs.

---

![Slide 26](../slide_outputs/slide_images/onboarding_26.png)

If you need to run the same analysis on many inputs, don’t write a loop of qsub commands. Use a job array. You submit one job file once, and the scheduler runs it as many tasks, each with a different task ID that your script can use to pick its input. An array can have up to ten thousand tasks, and it counts as a single job against your limit. If each task only takes a few minutes, group several into one task, because starting a job has overhead.

---

![Slide 27](../slide_outputs/slide_images/onboarding_27.png)

A few commands will help you keep an eye on your jobs. Q stat dash j explains why a job is still waiting. Q stat plus with plus r percent shows how much of the CPU you asked for a running job actually uses. After a job finishes, q acct shows what it really used, including its peak memory. Use that to adjust your requests for the next jobs, so you’re not holding back resources nobody can use. Q del deletes a job. The cluster status page shows the same information as graphs, along with how busy each queue is.

---

![Slide 28](../slide_outputs/slide_images/onboarding_28.png)

Sometimes you need to work interactively, for example to compile code, test a command before putting it in a job, or install software with conda. Do that on a compute node, not a login node, by running q r s h. It gives you a shell on a compute node for up to forty eight hours. You can ask for more CPUs or a GPU the same way as in a job. Jupyter and VS Code can run inside a q r s h session and connect to your browser over an ssh tunnel, and there is a dedicated RStudio server that you can open directly in your browser.

---

![Slide 29](../slide_outputs/slide_images/onboarding_29.png)

Most software on Hydra is installed as modules. Search for a package with module avail and grep, read how to run it with module help, and put it on your path with module load. Remember to put the module load lines inside your job file, because jobs don’t inherit the modules you loaded at the login prompt. For anything that isn’t installed, you can install it yourself into your own space with conda or mamba. Run the install inside a q r s h session, because conda’s solving step uses a lot of CPU and will get killed on a login node.

---

![Slide 30](../slide_outputs/slide_images/onboarding_30.png)

Hydra is shared by hundreds of people. This section covers what we ask of everyone so the cluster keeps working for all of us.

---

![Slide 31](../slide_outputs/slide_images/onboarding_31.png)

Here are the rules for a shared cluster. Don’t compute on the login nodes. Request every CPU your program uses, and tell it how many it has. Reserve the memory you need and no more, because unused reservations block other people’s jobs. Start small: run one job, check what it used, then scale up. Don’t flood the scheduler with thousands of tiny jobs. Give jobs that run at the same time different output files. Save checkpoints in long jobs. And treat the disks as working space, not an archive. If you are ever unsure, ask yourself whether the cluster would still work if dozens of people did the same thing at once.

---

![Slide 32](../slide_outputs/slide_images/onboarding_32.png)

Automated checks watch the cluster and email you when something you own is outside the limits. You’ll hear from us if a process on a login node uses too much CPU, if a job uses much less or much more CPU than it requested, if a job has been running for over a day and a half while doing almost nothing, if you reserved far more memory than a job uses, or if you’re close to filling a quota. If you get a warning about a hosed or oversubscribed job, please reply within twenty four hours so we can decide together what to do. When the cluster is busy, inefficient and oversubscribed jobs are killed.

---

![Slide 33](../slide_outputs/slide_images/onboarding_33.png)

We communicate by email, and we expect you to read it. Warnings about your jobs, notices about files being scrubbed, account expiry reminders, and announcements of changes all go to the address in the dot forward file in your Hydra home directory. We set it to your Smithsonian address when we create your account. If you’d rather receive mail elsewhere, put a single address in that file. Please don’t ignore warnings, because jobs that aren’t corrected get killed.

---

![Slide 34](../slide_outputs/slide_images/onboarding_34.png)

By using Hydra you agree to its usage policies. Hydra is an official Smithsonian system, so the Institution’s computer use directive, S D 931, applies, and you have no expectation of privacy. Two things can cost you your account: sharing your login with anyone, and storing your data under someone else’s account to get around your quota. If you need more space, just ask us. When an account expires, its data can be deleted after thirty days, so if you are leaving the Smithsonian, save your data or hand it over to your supervisor before you go.

---

![Slide 35](../slide_outputs/slide_images/onboarding_35.png)

Finally, here’s how to get help.

---

![Slide 36](../slide_outputs/slide_images/onboarding_36.png)

For questions and problems, email S I H P C at s i dot e d u. To help us help you quickly, include your Hydra username, the job ID, the command or job file you ran, the exact error message, and what you expected to happen. The admin address is only for replying to warnings about hosed or oversubscribed jobs and for unlocking accounts whose passwords expired more than two weeks ago. Hydra support is nobody’s full-time job, so we appreciate your patience, and we will do our best to help you get your science done.

---

![Slide 37](../slide_outputs/slide_images/onboarding_37.png)

We plan to run an introductory hands-on workshop every quarter, announced on the H P C C L mailing list, plus advanced workshops on topics like job arrays, shell scripting, installing software and conda. Their materials are online. If you’d like a workshop on another topic or a session for your group, let us know. Our workshops follow the Carpentries code of conduct.

---

![Slide 38](../slide_outputs/slide_images/onboarding_38.png)

If Hydra contributes to a paper, a poster, or a presentation, please cite it using its D O I, and send us the reference. Those citations are how we show what the cluster produces, and they’re what we point to when we ask for more resources.

---

![Slide 39](../slide_outputs/slide_images/onboarding_39.png)

Here’s what to do next. Log in and find your scratch directory. Work through the quick start on the documentation site, which walks you through your first job in about five minutes. Find an example that looks like your own work and copy it. Run one real job, check what it used, and then scale up. And consider joining the next quarterly workshop. Thanks for watching, and welcome to Hydra.

---

![Slide 40](../slide_outputs/slide_images/onboarding_40.png)

Here is a cheat sheet of the commands we covered today. You’ll find all of them, with much more detail, on the documentation site.
