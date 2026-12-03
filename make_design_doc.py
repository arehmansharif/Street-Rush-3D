#!/usr/bin/env python3
"""STREET RUSH - Design & Working Rules document generator (real values from main.gd v6.2)."""
import sys
from fpdf import FPDF

BUILD_SIZE = sys.argv[1] if len(sys.argv) > 1 else "TBD"

NAVY = (6, 17, 48)
NAVY2 = (16, 32, 72)
RED = (200, 30, 45)
GOLD = (240, 190, 20)
BLUE = (40, 130, 220)
LIGHT = (238, 242, 250)
LIGHT2 = (222, 230, 244)
DARK = (30, 34, 44)
GREY = (95, 105, 125)
WHITE = (255, 255, 255)

class Doc(FPDF):
    def footer(self):
        self.set_y(-12)
        self.set_font("helvetica", "", 8)
        self.set_text_color(*GREY)
        self.cell(0, 8, f"STREET RUSH - Design & Working Rules - v6.2 - Page {self.page_no()}/{{nb}}", align="C")

pdf = Doc("P", "mm", "A4")
pdf.alias_nb_pages()
pdf.set_margins(12, 10, 12)
pdf.set_auto_page_break(True, 16)
pdf.add_page()

def header_band():
    pdf.set_fill_color(*NAVY)
    pdf.rect(0, 0, 210, 46, "F")
    pdf.set_fill_color(*RED)
    pdf.rect(0, 46, 210, 2.2, "F")
    pdf.set_xy(12, 9)
    pdf.set_font("helvetica", "B", 27)
    pdf.set_text_color(*WHITE)
    pdf.cell(0, 10, "STREET RUSH")
    pdf.set_xy(12, 21)
    pdf.set_font("helvetica", "B", 13)
    pdf.set_text_color(*GOLD)
    pdf.cell(0, 7, "Game Design & Working Rules (Backend)")
    pdf.set_xy(12, 30)
    pdf.set_font("helvetica", "", 10)
    pdf.set_text_color(190, 205, 235)
    pdf.cell(0, 6, "Dream. Drive. Race. Become a Champion!   |   v6.2   |   Godot 4.3   |   Android - com.streetrush.game")
    pdf.set_y(54)

def section(title, note=None):
    if pdf.get_y() > 252:
        pdf.add_page()
    pdf.set_fill_color(*NAVY2)
    pdf.set_text_color(*WHITE)
    pdf.set_font("helvetica", "B", 12.5)
    pdf.cell(0, 8, "  " + title, new_x="LMARGIN", new_y="NEXT", fill=True)
    pdf.set_fill_color(*RED)
    pdf.rect(12, pdf.get_y(), 186, 0.8, "F")
    pdf.ln(2.5)
    pdf.set_text_color(*DARK)
    if note:
        para(note)

def para(txt, size=10.5):
    pdf.set_font("helvetica", "", size)
    pdf.set_text_color(*DARK)
    pdf.set_x(12)
    pdf.multi_cell(186, 5.2, txt)
    pdf.ln(1)

def bullets(items):
    pdf.set_font("helvetica", "", 10.5)
    pdf.set_text_color(*DARK)
    for it in items:
        pdf.set_x(12)
        pdf.set_text_color(*RED)
        pdf.cell(5, 5.2, "-")
        pdf.set_text_color(*DARK)
        pdf.multi_cell(181, 5.2, it)
    pdf.ln(1)

def table(headers, rows, widths):
    if pdf.get_y() + 10 + len(rows) * 7 > 280:
        pdf.add_page()
    pdf.set_x(12)
    pdf.set_font("helvetica", "B", 9.5)
    pdf.set_fill_color(*NAVY)
    pdf.set_text_color(*WHITE)
    for h, w in zip(headers, widths):
        pdf.cell(w, 7, " " + h, border=0, fill=True)
    pdf.ln()
    pdf.set_font("helvetica", "", 9.5)
    for i, row in enumerate(rows):
        pdf.set_fill_color(*(LIGHT if i % 2 == 0 else LIGHT2))
        pdf.set_text_color(*DARK)
        for val, w in zip(row, widths):
            pdf.cell(w, 6.6, " " + str(val), border=0, fill=True)
        pdf.ln()
    pdf.ln(2.5)

header_band()

section("1. GAME OVERVIEW - CORE LOOP")
para("STREET RUSH is an endless traffic racing game. One race runs until the player crashes. "
     "The player dodges traffic, collects coins, does near-misses and uses nitro to build a high score. "
     "Coins earned in races are spent in the Garage on new cars and bikes, paint colours and performance upgrades. "
     "Missions, a Daily Reward and Daily Tasks give extra coins. After every crash the player can watch a slow-motion "
     "Crash Review replay of the last seconds. All progress is saved on the phone itself (no server, no login).")
bullets([
    "Race -> crash -> Crash Review (slow-motion replay, skippable) -> Game Over -> Results -> Retry / Menu.",
    "Score = Distance points + Coin points + Near-Miss points (full formula in Section 8).",
    "Target device for performance: HONOR X7c. Landscape mode, thumb buttons, optional tilt steering.",
])

section("2. SCREEN FLOW")
para("Welcome (STREET RUSH logo, 'WELCOME BACK, RACER!', car on the showroom stand, TAP TO CONTINUE) -> Main Menu. "
     "On the menu: big PLAY button on the left, GARAGE / CARS / MISSIONS / SETTINGS below it, and BEST score, coins and the "
     "DAILY button at the top right. PLAY opens Car Selection with the current car; choosing an owned car continues to Map "
     "Selection ('NEXT: SELECT MAP'), and RACE starts the race. During a race: HUD + Pause. After a crash: Crash Review, "
     "then Game Over and Results (full score breakdown).")
table(["Screen", "What happens there"],
      [["Welcome", "Logo, welcome line, showcase car on the stand, tap to continue"],
       ["Main Menu", "PLAY, GARAGE, CARS, MISSIONS, SETTINGS, DAILY, best score + coins"],
       ["Car Selection", "7 vehicles, drag to orbit, stat bars, price or SELECT / NEXT"],
       ["Map Selection", "5 photo cards (3 + 2), difficulty + reward, RACE button"],
       ["Race (HUD)", "Score, distance, coins, speed, nitro gauge, pause, touch controls, horn"],
       ["Pause", "Resume, Restart, Main Menu"],
       ["Garage", "4 upgrades (Speed / Handling / Braking / Nitro) + paint selection"],
       ["Missions", "6 missions, progress, CLAIM reward button"],
       ["Daily", "+500 daily reward + 3 Daily Tasks with their own rewards"],
       ["Crash Review", "Slow-motion replay of the crash (about 4.5 s recorded), SKIP button"],
       ["Game Over / Results", "Distance, score, coins earned, NEW BEST marker, full breakdown"]],
      [38, 148])

section("3. CONTROLS & INPUT RULES")
bullets([
    "Multi-touch is tracked finger by finger: every finger is matched to the button under it (steer left/right, BRAKE, RACE, NITRO). Holding BRAKE does not block steering - all buttons work at the same time. HORN is a tap button above BRAKE.",
    "Hold buttons are visual only; the game reads real touch positions, so a second finger always registers.",
    "Sensor (Tilt) control can be switched on in Settings: the steer buttons disappear and the car steers by tilting the phone. The tilt zero point and the landscape direction are calibrated automatically during the race countdown. BRAKE / RACE / NITRO / HORN stay as buttons.",
    "Steering is smooth (not lane jumps): the car slides sideways, faster at higher speed.",
    "After Resume from pause, the hint line reappears briefly because held fingers are released by the pause - the player touches again to continue.",
    "Keyboard also works for testing: arrows / WASD.",
    "When a race starts, all held inputs are reset so no button gets 'stuck'.",
    "Android Back button: in a race it pauses; on other screens it goes back to the menu; on the menu it asks for a second press within 2 seconds before quitting.",
])

section("4. DRIVING RULES (SPEED MODEL)")
table(["Rule", "How it works"],
      [["Acceleration", "Speed grows 9 m/s per sec (+0.9 per Nitro-upgrade level). x1.35 while boosting"],
       ["Top speed", "Fixed per vehicle (Section 11) + 1.2 m/s per Speed-upgrade level"],
       ["Brake", "Deceleration 34 m/s per sec (+3 per Braking level) - strong, arcade feel"],
       ["Coasting", "No button pressed: car slows gently at 4 m/s per sec"],
       ["Steering speed", "7.5 m/s sideways (+0.5 per Handling level), scaled by speed"],
       ["Road limits", "Car is clamped to the road (x between -4.1 and +4.1), 4 lanes at x = -3.6, -1.2, +1.2, +3.6"],
       ["Countdown", "3 - 2 - 1 - GO (about 3.4 s); the car can drive from GO. Race time only counts while driving"],
       ["Car feel", "Car leans into steering, pitches under acceleration/braking, wheels spin with speed"]],
      [34, 152])

section("5. NITRO RULES")
bullets([
    "Nitro bar starts full (100) in every race.",
    "Holding NITRO activates boost by itself - RACE does not need to be held at the same time. The car accelerates on nitro alone.",
    "Boost: top speed x 1.35 and faster acceleration. Blue flames appear at the exhausts, camera FOV widens, speed streaks show, engine pitch rises.",
    "Drain: 24 points per second while boosting (about 4 seconds of boost from a full bar).",
    "Refill: +10 per second when not boosting, +3 per coin collected, +12 per near-miss.",
    "Lockout: if the bar empties while NITRO is held, boost stays off until the finger is lifted and pressed again.",
    "Nitro seconds are counted for the 'Nitro 10 sec' mission.",
])

section("6. TRAFFIC, SPAWNING & NEAR-MISS RULES")
bullets([
    "Traffic: 12 vehicle types (two sedans, muscle car, police car, luxury car, fire truck, monster truck, ice-cream van, jeep, box truck, truck cab, motorcycle). They spawn 170 m ahead and drive at about 32-54 km/h; a difficulty ramp raises their speed (up to +4 m/s) and density as the race distance grows. Motorcycles are faster and sway slightly. Maximum 16 traffic vehicles at once.",
    "Free-lane guarantee: a vehicle only spawns in a lane that is clear near the spawn point, so the road is never fully blocked. Traffic can also drift to a neighbouring lane when that lane is free.",
    "Coins spawn every 0.6-1.3 s while driving: 45% of the time a line of 4 coins in one lane, otherwise a single coin. Coins never spawn inside traffic. A magnet pulls nearby coins to the car.",
    "NEAR-MISS: judged at the moment a traffic vehicle crosses the player's position. If the gap between the two bodies is more than 0.05 m and less than 0.90 m (and speed is above 18 km/h), it counts as a near-miss. A vehicle that already scraped the player gives no near-miss for that pass.",
    "The road is endless: 9 road segments of 20 m are recycled forever; roadside buildings/trees/bridges are rebuilt per segment for the selected map. Big set pieces (flyover, gantry, stone bridge, tunnel, landmark) never appear in the first 60 m of a race.",
])

section("7. COLLISION RULES (CRASH vs BUMP vs SCRAPE)")
para("Every vehicle has its own real half-width and half-length (measured from its 3D model), so big trucks have big hitboxes "
     "and bikes have small ones. The overlap test uses: length distance < player half-length + traffic half-length - 0.22 m, "
     "and lane distance < player half-width + traffic half-width - 0.2 m, only while speed is above about 2 km/h.")
table(["Contact type", "Result"],
      [["Front or side hit (deep overlap)", "CRASH - race ends: slow motion (0.22x for 0.55 s), crash sound, sparks, camera shake, vibration, then Crash Review"],
       ["Light touch from BEHIND (traffic at the player's rear, shallow overlap)", "BUMP only - no crash. The traffic vehicle is pushed back and slowed, small camera shake"],
       ["Shallow side contact", "SCRAPE - no crash. The traffic vehicle is pushed aside, the player loses a little speed, sparks and shake. That vehicle gives no near-miss afterwards"],
       ["Deep overlap any side", "CRASH - treated as a real collision"]],
      [62, 124])
para("Why the bump/scrape rules exist: in real traffic flow a vehicle touching the player's rear bumper or side should not "
     "always end the race. These rules were added after phone testing showed touches causing unfair game-overs.")

section("8. SCORING SYSTEM")
para("Total Score = Distance (1 point per metre) + Coins (50 points each) + Near-Miss points.")
table(["Near-Miss combo", "Points"],
      [["1st near-miss", "100"],
       ["2nd within 4 seconds (combo x2)", "200"],
       ["3rd within 4 seconds (combo x3)", "300"],
       ["4th (combo x4)", "400"],
       ["5th and above (combo x5, max)", "500"]],
      [93, 93])
bullets([
    "The combo chain breaks if 4 seconds pass without a near-miss. Every 500 m a milestone popup shows.",
    "The HUD shows the live score. The Results screen shows the full breakdown: distance points, coin points, near-miss points, best combo, max speed and time.",
    "If the score beats the saved best, 'NEW BEST' is shown on Game Over and Results.",
    "Coins collected in a race are converted to bank coins at 3 x the map's reward multiplier (Section 10) when the race ends. Leaving a race early (Pause -> Menu or Pause -> Restart) banks the same partial progress - nothing is lost.",
])

section("9. ECONOMY - COINS, UPGRADES, DAILY")
para("One coin pickup = 1 coin. At a normal pace the first purchasable car (2,000) takes about 11 minutes of good racing "
     "and the most expensive vehicle (12,000) about an hour, so unlocking vehicles stays a real goal and distance/near-miss "
     "skill matters in the score again.")
table(["Upgrade (Garage)", "Effect per level", "Cost", "Max"],
      [["Speed", "Top speed +1.2 m/s (about +4.3 km/h)", "100 + 100 x current level", "Lv 5"],
       ["Handling", "Steering speed +0.5", "100 + 100 x current level", "Lv 5"],
       ["Braking", "Brake power +3", "100 + 100 x current level", "Lv 5"],
       ["Nitro", "Acceleration +0.9 (stronger boost pull)", "100 + 100 x current level", "Lv 5"]],
      [36, 62, 52, 36])
bullets([
    "Upgrade costs: Lv0->1 = 100, then 200, 300, 400, 500 coins.",
    "Daily Reward: +500 coins once per day (a new calendar day AND at least 20 hours since the last claim, so changing the phone clock does not work).",
    "Daily Tasks (reset every day): Drive 2 km (+300), Collect 40 coins (+400), Do 5 near-miss (+500).",
    "Mission rewards are claimed manually on the Missions screen (Section 12).",
    "Paint: every vehicle has 3 paint colours, free to switch in the Garage.",
])

section("10. MAPS")
table(["Map", "Difficulty", "Coin reward", "Traffic", "Look / special features"],
      [["City", "Medium", "x1.0", "Medium", "Daytime coastal city: sea, palms, towers set back from the road, flyover bridge, sign gantry"],
       ["Mountain", "Hard", "x1.3", "Dense", "Snow peaks, pine trees, stone bridge, tunnel portal, stone wall + barrier lines"],
       ["Desert", "Easy", "x1.1", "Light", "Sunset desert: mesas, dunes, cacti, fuel station, water tower"],
       ["Night City", "Hard", "x1.5", "Dense", "Night: dark towers, lit windows, neon road edges, billboards, flyover, gantry; player headlights switch on"],
       ["Village", "Easy", "x1.0", "Light", "Green village: houses, haystacks, stone walls, stream with bridge, landmark"]],
      [24, 22, 24, 20, 96])

section("11. VEHICLES")
table(["Vehicle", "Price (coins)", "Top speed", "Paints"],
      [["Sports Car", "Free (starter)", "~166 km/h", "Racing Red / Electric Blue / Neon Yellow"],
       ["Muscle Sedan", "2,000", "~173 km/h", "Electric Blue / Black / Orange"],
       ["Carbon Super Racer", "5,000", "~209 km/h", "Neon Yellow / Purple / Electric Blue"],
       ["Luxury GT", "8,000", "~220 km/h", "Black / Pearl White / Green"],
       ["Monster Pickup", "12,000", "~187 km/h", "Dark Grey / Orange / Racing Red"],
       ["Sports Bike", "3,000", "~194 km/h", "Racing Red / Electric Blue / Stealth Black"],
       ["Dirt Bike", "4,000", "~180 km/h", "Electric Blue / Orange / Racing Red"]],
      [36, 28, 26, 96])
para("All vehicles are original/generic designs - no real car brands or logos are used. Top speed also grows with the Speed "
     "upgrade (Section 9); the number shown in the game (heading, stat bar and vehicle card) is always the same upgraded value. "
     "Bikes lean much more in steering and have a single nitro flame and headlight.")

section("12. MISSIONS")
table(["Mission", "Target", "Reward"],
      [["Drive 5 km (total, all races)", "5,000 m", "500 coins"],
       ["Collect 100 coins (total)", "100 coins", "800 coins"],
       ["Reach 200 km/h", "200 km/h", "2,000 coins"],
       ["10 near-miss (total)", "10", "1,000 coins"],
       ["Nitro 10 sec (total)", "10 sec", "600 coins"],
       ["Survive 90 sec (in 1 race)", "90 sec", "1,200 coins"]],
      [80, 40, 66])

section("13. SAVE SYSTEM (LOCAL, ON-PHONE)")
bullets([
    "Everything is saved in one local file on the phone (Godot ConfigFile). No account, no internet needed.",
    "The save is written atomically (temporary file, then rename) and the previous save is kept as a backup; if the main file is ever damaged, the game loads the backup. Loaded values are validated and clamped.",
    "Saved: coin bank, high score, best distance/speed/survival, selected vehicle + owned vehicles, paint, upgrade levels, selected map, claimed missions, lifetime totals (distance, coins, near-misses, nitro time), daily reward/task state, and settings (music / SFX / vibration / graphics / controls / crash review).",
    "Progress is saved after every race, purchase and settings change. Updating the app keeps the save, because the package name and signing key never change.",
    "Returning to the Main Menu clears leftover traffic/coins from the race world, so the menu scene is always clean.",
])

section("14. SOUND SYSTEM")
bullets([
    "All sounds are pre-rendered WAV files synthesised by the developer - no copyrighted audio files, and nothing is generated at runtime.",
    "Engine: a perfectly periodic loop (no clicks) whose pitch and volume follow the car's speed (higher pitch on nitro).",
    "Effects: nitro whoosh, coin ding, near-miss whoosh, crash burst, dual-tone horn, UI click on every button.",
    "Music: a 16-second synth loop in the menus and races.",
    "Settings toggles for Music and SFX apply instantly. Crash also vibrates the phone (can be turned off).",
])

section("15. GRAPHICS & PERFORMANCE RULES")
bullets([
    "Graphics setting: Low = shadows and glow OFF (smoothest), Medium = shadows on + light glow, High = stronger glow. A first install starts on Low; saved settings are always kept.",
    "Night City uses brighter ambient light so the player's car stays visible; the player's headlights switch on there. In City, ambient light is a neutral colour so car paint looks correct in shade.",
    "The game targets a stable frame rate on HONOR X7c: low-poly models, recycled road segments, cached model measurements (no repeated geometry scans when spawning), and a capped number of objects on screen.",
])

section("16. BUILD INFORMATION")
table(["Item", "Value"],
      [["Current build", "v6.2 (versionCode 27), " + BUILD_SIZE + " APK"],
       ["Engine", "Godot 4.3, single-scene code-driven project"],
       ["Package / signing", "com.streetrush.game, same signing key for every build (updates keep progress)"],
       ["Not in this build", "Multiplayer, open world, ads, real car brands - by design (blueprint scope)"],
       ["Next planned work", "Vehicle model quality (structural rebuild in progress), then Play Store release build (AAB + release signing)"]],
      [40, 146])

pdf.output("/home/hatch/workspace/your_files/STREET_RUSH_Design_and_Rules_v6_2.pdf")
print("PDF written")
