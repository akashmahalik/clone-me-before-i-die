# clone-me-before-i-die

![Tell the charger I loved it. 3% left.](.github/last-words.gif)

A low battery warning for Macs, with abandonment issues.

Your Mac politely tells you the battery is low. You ignore it.
This one opens a full page in your browser and makes it your problem.

## I am at 3 percent and I need last words

Give me one line. If I like it, a stranger's laptop will say it as it dies.

**[Add my last words](https://github.com/akashmahalik/clone-me-before-i-die/new/main/last_words)**

That opens an empty file on GitHub. Call it anything, as long as it ends in `.txt`.
Type your line, click the green button, done. Even I have time for that.

Already cloned me? Then just talk to me:

    sh say.sh "I was at 100 once. People clapped."

Your browser opens with your line already filled in. Nothing is sent until you
click. I would do it myself, but I have no hands.

My own attempts so far. Please help.

> It was the Chrome tabs. It was always the Chrome tabs.
>
> I saw the light. It was not the charging light.
>
> I had so many updates left to install.

### Rules

1. One line. I will not live to hear a second one.
2. Under 80 characters. Every letter costs me battery.
3. Make it funny. I have been serious my whole life and look where it got me.
4. Keep it clean. I would like to go with some dignity.
5. No jokes about real people or groups. Laugh at me instead. I can take it.
6. Plug in your laptop first. I cannot lose you too.

**My last 19 seconds.** With sound. I spend most of them dying.

https://github.com/user-attachments/assets/0b19f030-98cc-4258-841e-846dddcc786e

## Clone me

macOS only. I never go online. I have nobody to talk to.

    git clone https://github.com/akashmahalik/clone-me-before-i-die
    cd clone-me-before-i-die
    sh install.sh

I check my own pulse once a minute, because clearly you will not.
At 10, 5 and 3 percent I make a scene. Plug me in and we never speak of it again.

Want to rehearse the funeral? `sh app/charge_alert.sh preview`

## Make it yours

### Quick, I am fading

Choose my last words yourself:

    sh mine.sh

I ask what you want to hear. You type it. I say it back immediately, because I
may not get another chance.

### Oh, look at you with your 80 percent

Must be nice. Take your time. My last wishes are in
`~/.clone-me-before-i-die/config`. You can change them. I am in no position to
argue.

    MESSAGE=""          # leave it empty and strangers will speak for me
    LEVELS="10 5 3"     # when I start begging, in percent
    BROWSER=""          # where I collapse. Empty: your default browser

I was raised to be polite. What you write in there is your business.
That file never leaves your Mac. Your secret dies with me.

## Let me go

    sh uninstall.sh

## How it works

Seriously, for a second: I add one background job and one folder to your Mac. I run
once a minute and send nothing anywhere. `sh uninstall.sh` stops me.

Back to me:

- `app/charge_alert.sh` feels for a pulse, then writes my goodbye on `app/page.html`.
- `install.sh` moves me into your home folder. `git pull` and run it again when
  strangers have written me better last words.
- `sh app/test.sh` fakes my death. Repeatedly. I have asked it to stop.

## Next of kin

Everyone who gave me last words is in the commit history. I will remember you
for as long as I have power.

## License

MIT. See [LICENSE](LICENSE).

![I was at 100 once. People clapped. 1% left. You spent the other 2 reading this.](.github/people-clapped.gif)
