using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Media;
using System.Runtime.InteropServices;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows.Forms;

namespace HeroBuddyWin
{
    public class HeroProfile
    {
        public string Id;
        public string ShortName;
        public string FullName;
        public string RealName;
        public string Folder;
        public string Greeting;
        public string PowerLine;
        public string Quote;
        public Color Accent;
        public Color SledColor;

        public HeroProfile(string id, string shortName, string fullName, string realName, string folder,
            string greeting, string powerLine, string quote, Color accent, Color sledColor)
        {
            Id = id; ShortName = shortName; FullName = fullName; RealName = realName; Folder = folder;
            Greeting = greeting; PowerLine = powerLine; Quote = quote; Accent = accent; SledColor = sledColor;
        }
    }

    public static class HeroCatalog
    {
        public static readonly HeroProfile[] All = new HeroProfile[]
        {
            new HeroProfile("thor", "Thor", "Thor Odinson", "God of Thunder", "pixel_thor",
                "For Asgard!", "Thunder strikes!", "Bring me Thanos!", Color.Cyan, Color.FromArgb(62, 76, 122)),
            new HeroProfile("iron", "Iron", "Iron Man", "Tony Stark", "pixel_iron",
                "Suit online. Ready!", "Thrusters engaged!", "I am Iron Man.", Color.Cyan, Color.FromArgb(216, 42, 46)),
            new HeroProfile("spidey", "Spidey", "Spider-Man", "Peter Parker", "pixel_spidey",
                "Hey! Friendly buddy!", "Thwip!", "With great power...", Color.White, Color.FromArgb(30, 94, 210)),
            new HeroProfile("cap", "Cap", "Captain America", "Steve Rogers", "pixel_cap",
                "Avengers, assemble!", "Shield ricochet!", "I can do this all day.", Color.Red, Color.FromArgb(34, 86, 178)),
            new HeroProfile("hulk", "Hulk", "The Hulk", "Bruce Banner", "pixel_hulk",
                "HULK READY!", "HULK SMASH!", "Hulk smash!", Color.LimeGreen, Color.FromArgb(118, 66, 152)),
            new HeroProfile("widow", "Widow", "Black Widow", "Natasha Romanoff", "pixel_widow",
                "Target acquired.", "Widow's Bite!", "I've got red in my ledger.", Color.Cyan, Color.FromArgb(46, 48, 62)),
            new HeroProfile("hawkeye", "Hawkeye", "Hawkeye", "Clint Barton", "pixel_hawkeye",
                "Bullseye ready!", "Trick arrow out!", "I got a bow and arrow.", Color.MediumPurple, Color.FromArgb(132, 62, 196)),
            new HeroProfile("panther", "Panther", "Black Panther", "T'Challa", "pixel_panther",
                "Wakanda Forever!", "Kinetic surge!", "Wakanda Forever!", Color.MediumOrchid, Color.FromArgb(52, 36, 86)),
            new HeroProfile("scarlet", "Wanda", "Scarlet Witch", "Wanda Maximoff", "pixel_scarlet",
                "Reality bends!", "Chaos magic!", "I don't need you to tell me who I am.", Color.DeepPink, Color.FromArgb(174, 30, 62)),
            new HeroProfile("strange", "Strange", "Doctor Strange", "Stephen Strange", "pixel_strange",
                "Portal open!", "Mystic arts!", "Dormammu, I've come to bargain.", Color.Orange, Color.FromArgb(184, 40, 52)),
            new HeroProfile("doom", "Doom", "Doctor Doom", "Victor von Doom", "pixel_doom",
                "There is only DOOM!", "Bow before DOOM!", "There is only Doom!", Color.SpringGreen, Color.FromArgb(34, 98, 62)),
            new HeroProfile("custom", "Custom", "Custom Buddy", "Your Pet Pack", "pixel",
                "Woof! Ready to help!", "Zoomies!", "Good human!", Color.HotPink, Color.FromArgb(122, 86, 56))
        };

        public static HeroProfile Get(string id)
        {
            for (int i = 0; i < All.Length; i++)
                if (All[i].Id == id) return All[i];
            return All[0];
        }

        public static string AutoRival(string heroId)
        {
            if (heroId == "doom") return "strange";
            if (heroId == "strange") return "doom";
            if (heroId == "iron") return "spidey";
            if (heroId == "spidey") return "iron";
            if (heroId == "thor") return "hulk";
            if (heroId == "hulk") return "thor";
            if (heroId == "cap") return "iron";
            if (heroId == "widow") return "hawkeye";
            if (heroId == "hawkeye") return "widow";
            if (heroId == "scarlet") return "strange";
            if (heroId == "panther") return "cap";
            return "spidey";
        }

        public static void GetBanter(string mainId, string partnerId, out string line1, out string line2)
        {
            if ((mainId == "doom" && partnerId == "strange") || (mainId == "strange" && partnerId == "doom"))
            {
                line1 = mainId == "doom" ? "DOOM bows to no sorcerer!" : "Mind the cloak, Victor.";
                line2 = mainId == "doom" ? "Careful with that ego, Victor." : "Bah! Latverian magic is supreme!";
                return;
            }
            if ((mainId == "iron" && partnerId == "spidey") || (mainId == "spidey" && partnerId == "iron"))
            {
                line1 = mainId == "iron" ? "Kid, don't touch that button." : "Hey Mr. Stark!!";
                line2 = mainId == "iron" ? "Whoa Mr. Stark, cool upgrade!" : "Eyes on the task, Underoos!";
                return;
            }
            if ((mainId == "thor" && partnerId == "hulk") || (mainId == "hulk" && partnerId == "thor"))
            {
                line1 = mainId == "thor" ? "Surely I am strongest Avenger!" : "HULK STRONGEST AVENGER!";
                line2 = mainId == "thor" ? "NO! HULK STRONGEST!!" : "Haha! Point Break disagrees!";
                return;
            }
            if ((mainId == "cap" && partnerId == "iron") || (mainId == "iron" && partnerId == "cap"))
            {
                line1 = mainId == "cap" ? "I can do this all day." : "Doth mother know you wear drapes?";
                line2 = mainId == "cap" ? "Yeah, I know, Cap." : "Focus up, Stark!";
                return;
            }
            line1 = Get(mainId).Greeting;
            line2 = partnerId == "doom" ? "There is only DOOM!" : Get(partnerId).Quote;
        }
    }

    public class SpritePack
    {
        public Bitmap Idle;
        public Bitmap Hold;
        public Bitmap Celebrate;
        public List<Bitmap> Walk = new List<Bitmap>();
        public List<Bitmap> PatWag = new List<Bitmap>();
        public List<Bitmap> PatHappy = new List<Bitmap>();
        public List<Bitmap> PatTilt = new List<Bitmap>();
        public List<Bitmap> PatPaw = new List<Bitmap>();
        public List<Bitmap> PatBelly = new List<Bitmap>();
        public string PhotoPath;
    }

    public static class SpriteLoader
    {
        private static Bitmap KeyChromaEdgeFlood(Bitmap src)
        {
            int w = src.Width, h = src.Height;
            Bitmap bmp = new Bitmap(w, h, PixelFormat.Format32bppArgb);
            using (Graphics g = Graphics.FromImage(bmp))
            {
                g.InterpolationMode = InterpolationMode.NearestNeighbor;
                g.DrawImage(src, 0, 0, w, h);
            }

            Rectangle rect = new Rectangle(0, 0, w, h);
            BitmapData data = bmp.LockBits(rect, ImageLockMode.ReadWrite, PixelFormat.Format32bppArgb);
            int stride = data.Stride;
            byte[] buf = new byte[stride * h];
            Marshal.Copy(data.Scan0, buf, 0, buf.Length);

            bool[] visited = new bool[w * h];
            Queue<int> qx = new Queue<int>();
            Queue<int> qy = new Queue<int>();

            Func<int, int, bool> isChroma = delegate(int x, int y)
            {
                int idx = y * stride + x * 4;
                int b = buf[idx], g = buf[idx + 1], r = buf[idx + 2], a = buf[idx + 3];
                if (a == 0) return false;
                int maxRB = r > b ? r : b;
                return g > 175 && (g - maxRB) > 75 && r < 120 && b < 120;
            };

            for (int x = 0; x < w; x++)
            {
                if (isChroma(x, 0)) { visited[x] = true; qx.Enqueue(x); qy.Enqueue(0); }
                if (isChroma(x, h - 1)) { visited[(h - 1) * w + x] = true; qx.Enqueue(x); qy.Enqueue(h - 1); }
            }
            for (int y = 1; y < h - 1; y++)
            {
                if (isChroma(0, y)) { visited[y * w] = true; qx.Enqueue(0); qy.Enqueue(y); }
                if (isChroma(w - 1, y)) { visited[y * w + (w - 1)] = true; qx.Enqueue(w - 1); qy.Enqueue(y); }
            }

            int[] dx = new int[] { 1, -1, 0, 0 };
            int[] dy = new int[] { 0, 0, 1, -1 };
            while (qx.Count > 0)
            {
                int cx = qx.Dequeue();
                int cy = qy.Dequeue();
                int idx = cy * stride + cx * 4;
                buf[idx] = 0; buf[idx + 1] = 0; buf[idx + 2] = 0; buf[idx + 3] = 0;
                for (int k = 0; k < 4; k++)
                {
                    int nx = cx + dx[k], ny = cy + dy[k];
                    if (nx >= 0 && nx < w && ny >= 0 && ny < h)
                    {
                        int ni = ny * w + nx;
                        if (!visited[ni] && isChroma(nx, ny))
                        {
                            visited[ni] = true;
                            qx.Enqueue(nx);
                            qy.Enqueue(ny);
                        }
                    }
                }
            }

            Marshal.Copy(buf, 0, data.Scan0, buf.Length);
            bmp.UnlockBits(data);
            return bmp;
        }

        private static Bitmap LoadSingle(string path)
        {
            if (!File.Exists(path)) return null;
            using (Bitmap raw = new Bitmap(path))
                return KeyChromaEdgeFlood(raw);
        }

        private static List<Bitmap> LoadStrip(string path, int frames, Bitmap fallback)
        {
            List<Bitmap> list = new List<Bitmap>();
            if (!File.Exists(path) || frames <= 0) { list.Add(fallback); return list; }
            using (Bitmap keyed = LoadSingle(path))
            {
                if (keyed == null) { list.Add(fallback); return list; }
                int fw = keyed.Width / frames;
                int fh = keyed.Height;
                for (int i = 0; i < frames; i++)
                {
                    Bitmap cell = new Bitmap(fw, fh, PixelFormat.Format32bppArgb);
                    using (Graphics g = Graphics.FromImage(cell))
                    {
                        g.InterpolationMode = InterpolationMode.NearestNeighbor;
                        g.DrawImage(keyed, new Rectangle(0, 0, fw, fh), new Rectangle(i * fw, 0, fw, fh), GraphicsUnit.Pixel);
                    }
                    list.Add(cell);
                }
            }
            return list;
        }

        public static SpritePack LoadPack(string baseDir, string heroId)
        {
            HeroProfile p = HeroCatalog.Get(heroId);
            string folder = Path.Combine(baseDir, p.Folder);
            if (!Directory.Exists(folder)) folder = Path.Combine(baseDir, "pixel");
            Bitmap idle = LoadSingle(Path.Combine(folder, "idle.png"));
            if (idle == null) return null;

            SpritePack pack = new SpritePack();
            pack.Idle = idle;
            pack.Hold = LoadSingle(Path.Combine(folder, "hold.png")) ?? idle;
            pack.Celebrate = LoadSingle(Path.Combine(folder, "celebrate.png")) ?? idle;
            pack.Walk = LoadStrip(Path.Combine(folder, "walk.png"), 4, idle);
            pack.PatWag = LoadStrip(Path.Combine(folder, "pat_wag.png"), 3, idle);
            pack.PatHappy = LoadStrip(Path.Combine(folder, "pat_happy.png"), 4, pack.Celebrate);
            pack.PatTilt = LoadStrip(Path.Combine(folder, "pat_tilt.png"), 2, idle);
            pack.PatPaw = LoadStrip(Path.Combine(folder, "pat_paw.png"), 4, pack.Hold);
            pack.PatBelly = LoadStrip(Path.Combine(folder, "pat_belly.png"), 4, pack.Celebrate);
            string photo = Path.Combine(folder, "photo.jpg");
            pack.PhotoPath = File.Exists(photo) ? photo : null;
            return pack;
        }
    }

    public static class SoundSynth
    {
        public static bool Enabled = true;

        public static void PlayTone(double f1, double f2, double durSec, double vol)
        {
            if (!Enabled) return;
            try
            {
                int sr = 22050;
                int count = (int)(sr * durSec);
                short[] samples = new short[count];
                double phase = 0;
                for (int i = 0; i < count; i++)
                {
                    double t = (double)i / Math.Max(1, count - 1);
                    double freq = f1 + (f2 - f1) * t;
                    double env = Math.Sin(Math.PI * t);
                    phase += (2.0 * Math.PI * freq) / sr;
                    double val = (Math.Sin(phase) * 0.75 + Math.Sin(phase * 2.0) * 0.25) * env * vol;
                    samples[i] = (short)(Math.Max(-1.0, Math.Min(1.0, val)) * 32767.0);
                }
                using (MemoryStream ms = new MemoryStream())
                using (BinaryWriter bw = new BinaryWriter(ms))
                {
                    int dataBytes = samples.Length * 2;
                    bw.Write(Encoding.ASCII.GetBytes("RIFF"));
                    bw.Write(36 + dataBytes);
                    bw.Write(Encoding.ASCII.GetBytes("WAVEfmt "));
                    bw.Write(16); bw.Write((short)1); bw.Write((short)1);
                    bw.Write(sr); bw.Write(sr * 2); bw.Write((short)2); bw.Write((short)16);
                    bw.Write(Encoding.ASCII.GetBytes("data"));
                    bw.Write(dataBytes);
                    for (int i = 0; i < samples.Length; i++) bw.Write(samples[i]);
                    ms.Position = 0;
                    SoundPlayer sp = new SoundPlayer(ms);
                    sp.Play();
                }
            }
            catch { }
        }

        public static void PlayArrival(string heroId)
        {
            if (heroId == "hulk") PlayTone(140, 58, 0.22, 0.30);
            else if (heroId == "doom") PlayTone(190, 125, 0.25, 0.24);
            else if (heroId == "cap") PlayTone(880, 1320, 0.14, 0.20);
            else if (heroId == "strange") PlayTone(520, 960, 0.18, 0.18);
            else PlayTone(420, 880, 0.16, 0.20);
        }

        public static void PlayCelebrate() { PlayTone(523, 1046, 0.22, 0.20); }
        public static void PlayPat(int stage) { PlayTone(420 + stage * 80, 580 + stage * 80, 0.08, 0.14); }
        public static void PlayBounce() { PlayTone(160, 290, 0.07, 0.14); }
    }

    public class BuddyReminder
    {
        public string Id;
        public string Text;
        public DateTime DueAt;
        public bool Done;
        public bool Delivered;
    }

    public static class PlainWordParser
    {
        public static BuddyReminder Parse(string raw)
        {
            string s = (raw ?? "").Trim();
            DateTime now = DateTime.Now;
            DateTime due = now.AddMinutes(15);
            string clean = s;

            Match rel = Regex.Match(s, @"\bin\s+(\d+)\s*(s|sec|secs|second|seconds|m|min|mins|minute|minutes|h|hr|hrs|hour|hours)\b", RegexOptions.IgnoreCase);
            if (rel.Success)
            {
                double val = double.Parse(rel.Groups[1].Value);
                string u = rel.Groups[2].Value.ToLower();
                if (u.StartsWith("s")) due = now.AddSeconds(val);
                else if (u.StartsWith("h")) due = now.AddHours(val);
                else due = now.AddMinutes(val);
                clean = s.Remove(rel.Index, rel.Length).Trim();
            }
            else if (s.ToLower().Contains("tonight"))
            {
                due = new DateTime(now.Year, now.Month, now.Day, 21, 0, 0);
                if (due <= now) due = now.AddHours(2);
                clean = Regex.Replace(s, "tonight", "", RegexOptions.IgnoreCase).Trim();
            }
            else
            {
                Match at = Regex.Match(s, @"\bat\s+(\d{1,2})(?::(\d{2}))?\s*(am|pm)?\b", RegexOptions.IgnoreCase);
                if (at.Success)
                {
                    int hr = int.Parse(at.Groups[1].Value);
                    int mn = at.Groups[2].Success ? int.Parse(at.Groups[2].Value) : 0;
                    string ap = at.Groups[3].Success ? at.Groups[3].Value.ToLower() : "";
                    if (ap == "pm" && hr < 12) hr += 12;
                    if (ap == "am" && hr == 12) hr = 0;
                    due = new DateTime(now.Year, now.Month, now.Day, Math.Min(23, Math.Max(0, hr)), Math.Min(59, Math.Max(0, mn)), 0);
                    if (due <= now) due = due.AddDays(1);
                    clean = s.Remove(at.Index, at.Length).Trim();
                }
            }

            BuddyReminder r = new BuddyReminder();
            r.Id = Guid.NewGuid().ToString();
            r.Text = string.IsNullOrEmpty(clean) ? s : clean;
            r.DueAt = due;
            return r;
        }
    }

    public class WindowLedge
    {
        public IntPtr Hwnd;
        public string Title;
        public float MinX, MaxX, Y;
    }

    public static class Win32Windows
    {
        private delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);

        [DllImport("user32.dll")]
        private static extern bool EnumWindows(EnumWindowsProc lpEnumFunc, IntPtr lParam);

        [DllImport("user32.dll")]
        private static extern bool IsWindowVisible(IntPtr hWnd);

        [DllImport("user32.dll")]
        private static extern bool IsIconic(IntPtr hWnd);

        [DllImport("user32.dll")]
        private static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

        [DllImport("user32.dll", CharSet = CharSet.Unicode)]
        private static extern int GetWindowText(IntPtr hWnd, StringBuilder lpString, int nMaxCount);

        [StructLayout(LayoutKind.Sequential)]
        private struct RECT { public int Left, Top, Right, Bottom; }

        public static List<WindowLedge> GetVisibleLedges(IntPtr myHwnd, Rectangle workArea, int spriteSize)
        {
            List<WindowLedge> list = new List<WindowLedge>();
            List<Rectangle> higher = new List<Rectangle>();
            EnumWindows(delegate(IntPtr hWnd, IntPtr lParam)
            {
                if (hWnd == myHwnd || !IsWindowVisible(hWnd) || IsIconic(hWnd)) return true;
                StringBuilder sb = new StringBuilder(128);
                GetWindowText(hWnd, sb, sb.Capacity);
                string title = sb.ToString().Trim();
                if (string.IsNullOrEmpty(title) || title == "Program Manager" || title == "HeroBuddy Control Panel") return true;

                RECT rc;
                if (!GetWindowRect(hWnd, out rc)) return true;
                int w = rc.Right - rc.Left;
                int h = rc.Bottom - rc.Top;
                if (w < 220 || h < 140) return true;

                int sy = rc.Top - workArea.Top;
                int sx = rc.Left - workArea.Left;
                Rectangle rect = new Rectangle(sx, sy, w, h);

                if (sy >= spriteSize * 0.65f && sy <= workArea.Height - spriteSize * 0.6f)
                {
                    float minX = Math.Max(8, sx + 16);
                    float maxX = Math.Min(workArea.Width - 8, sx + w - 16);
                    if (maxX - minX >= spriteSize * 1.1f)
                    {
                        Point mid = new Point((int)((minX + maxX) * 0.5f), sy + 2);
                        bool covered = false;
                        for (int i = 0; i < higher.Count; i++)
                            if (higher[i].Contains(mid)) { covered = true; break; }
                        if (!covered)
                        {
                            WindowLedge l = new WindowLedge();
                            l.Hwnd = hWnd; l.Title = title.Length > 18 ? title.Substring(0, 18) : title;
                            l.MinX = minX; l.MaxX = maxX; l.Y = sy;
                            list.Add(l);
                        }
                    }
                }
                higher.Add(rect);
                return true;
            }, IntPtr.Zero);
            return list;
        }
    }

    public class Particle
    {
        public float X, Y, Vx, Vy, Life, Decay, Size;
        public string Kind;
        public Color Col;
    }

    public class Projectile
    {
        public float X, Y, Vx, Vy;
        public string Kind;
        public int BouncesLeft, Life;
        public bool Returning;
    }

    public class Shockwave
    {
        public float Cx, Cy, Radius, MaxRadius;
        public Color Col;
    }

    public class Portal
    {
        public float Cx, Cy, Radius;
        public int Life;
    }

    public class GuestActor
    {
        public SpritePack Pack;
        public float X, Y, Vx, Vy;
        public bool FacingRight;
        public string Speech;
        public int LifeTicks;
    }

    public class HeroOverlayForm : Form
    {
        private readonly Color KeyColor = Color.FromArgb(255, 1, 254, 1);
        private readonly string BaseDir;
        private readonly Dictionary<string, SpritePack> PackCache = new Dictionary<string, SpritePack>();
        private readonly Random Rng = new Random();

        public string HeroId = "thor";
        public string DuoPref = ""; // "", "auto", or heroId
        public int SpriteSize = 96;
        public int PawsCount = 0;
        public bool PerchEnabled = true;
        public bool ChaseCursor = false;
        public List<BuddyReminder> Reminders = new List<BuddyReminder>();

        private SpritePack ActivePack;
        private string Mode = "idle"; // idle, walk, chase, toss, dragged, pat, celebrate, shield, hulk, portal, doom, scarlet, swing, fly, dash, sled, hold, stretch
        private float HeroX, HeroY, HeroVx, HeroVy;
        private bool FacingRight = true;
        private float ScaleX = 1f, ScaleY = 1f;
        private int TickCount = 0, SpriteFrame = 0, ModeTicks = 160;
        private float TargetX, TargetY, WebAnchorX, SwingAngle;
        private bool DidTeleport = false;
        private float HeroAlpha = 1f;

        private string SpeechText = null;
        private float SpeechLife = 0f;
        private int PatStage = -1;
        private float RubAccum = 0f;

        private bool Dragging = false, DragMoved = false, RightRubbing = false;
        private Point LastMouse;
        private float DragVx, DragVy;

        private List<WindowLedge> Ledges = new List<WindowLedge>();
        private IntPtr PerchedHwnd = IntPtr.Zero;
        private float PerchedOffsetX = 40f;

        private List<Particle> Particles = new List<Particle>();
        private List<Projectile> Projectiles = new List<Projectile>();
        private List<Shockwave> Shockwaves = new List<Shockwave>();
        private List<Portal> Portals = new List<Portal>();
        private List<GuestActor> Guests = new List<GuestActor>();
        private GuestActor DuoPartner = null;
        private string DuoPartnerId = "";
        private float DuoSpeechLife = 0f;
        private int DuoModeTicks = 120;
        private bool DuoWalking = false;
        private int BanterCooldown = 260;

        private BuddyReminder ActiveReminder = null;
        private NotifyIcon TrayIcon;
        private ControlPanelForm PanelForm;
        private Timer PhysicsTimer;
        private Timer SchedTimer;

        public HeroOverlayForm()
        {
            BaseDir = AppDomain.CurrentDomain.BaseDirectory;
            Rectangle wa = Screen.PrimaryScreen.WorkingArea;
            FormBorderStyle = FormBorderStyle.None;
            StartPosition = FormStartPosition.Manual;
            Bounds = wa;
            TopMost = true;
            ShowInTaskbar = false;
            BackColor = KeyColor;
            TransparencyKey = KeyColor;
            DoubleBuffered = true;

            HeroX = wa.Width - 180;
            HeroY = wa.Height - SpriteSize - 8;

            SwitchHero("thor", false);
            SetupTray();

            PhysicsTimer = new Timer();
            PhysicsTimer.Interval = 16; // ~60fps
            PhysicsTimer.Tick += OnPhysicsTick;
            PhysicsTimer.Start();

            SchedTimer = new Timer();
            SchedTimer.Interval = 1000;
            SchedTimer.Tick += OnSchedulerTick;
            SchedTimer.Start();

            ShowSpeech(HeroCatalog.Get(HeroId).Greeting, 2.8f);
        }

        private void SetupTray()
        {
            TrayIcon = new NotifyIcon();
            TrayIcon.Icon = SystemIcons.Application;
            TrayIcon.Text = "HeroBuddy - Avengers + Doctor Doom";
            TrayIcon.Visible = true;
            TrayIcon.Click += delegate(object s, EventArgs e)
            {
                MouseEventArgs me = e as MouseEventArgs;
                if (me == null || me.Button == MouseButtons.Left) TogglePanel();
            };

            ContextMenuStrip cms = new ContextMenuStrip();
            cms.Items.Add("Open Control Panel", null, delegate { TogglePanel(); });
            cms.Items.Add("Toggle Duo / Rival Mode", null, delegate { SetDuoPref(string.IsNullOrEmpty(DuoPref) ? "auto" : ""); });
            cms.Items.Add("Unleash Hero Power", null, delegate { UnleashPower(); });
            cms.Items.Add("Avengers Assemble!", null, delegate { TriggerAssemble(); });
            cms.Items.Add("Hop to Window", null, delegate { StartWindowHop(); });
            cms.Items.Add(new ToolStripSeparator());
            cms.Items.Add("Quit HeroBuddy", null, delegate { TrayIcon.Visible = false; Application.Exit(); });
            TrayIcon.ContextMenuStrip = cms;
        }

        public void TogglePanel()
        {
            if (PanelForm == null || PanelForm.IsDisposed)
                PanelForm = new ControlPanelForm(this);
            if (PanelForm.Visible) PanelForm.Hide();
            else { PanelForm.RefreshUI(); PanelForm.Show(); PanelForm.Activate(); }
        }

        private SpritePack GetPack(string id)
        {
            if (PackCache.ContainsKey(id)) return PackCache[id];
            SpritePack p = SpriteLoader.LoadPack(BaseDir, id);
            if (p != null) PackCache[id] = p;
            return p;
        }

        public void SwitchHero(string id, bool announce)
        {
            HeroId = id;
            SpritePack p = GetPack(id);
            if (p != null) ActivePack = p;
            if (DuoPref == "auto") SetDuoPref("auto");
            if (announce)
            {
                ScaleX = 1.24f; ScaleY = 0.78f;
                ShowSpeech(HeroCatalog.Get(id).Greeting, 2.4f);
                SoundSynth.PlayArrival(id);
            }
            Invalidate();
        }

        public void SetDuoPref(string pref)
        {
            DuoPref = pref ?? "";
            if (string.IsNullOrEmpty(DuoPref))
            {
                DuoPartner = null; DuoPartnerId = "";
                Invalidate();
                return;
            }
            string pid = DuoPref == "auto" ? HeroCatalog.AutoRival(HeroId) : DuoPref;
            if (pid == HeroId) pid = HeroCatalog.AutoRival(HeroId);
            SpritePack pack = GetPack(pid);
            if (pack == null) return;
            DuoPartnerId = pid;
            float floorY = Height - SpriteSize - 8;
            GuestActor g = new GuestActor();
            g.Pack = pack;
            g.X = Math.Max(30, Math.Min(Width - SpriteSize - 30, HeroX > Width * 0.5f ? HeroX - 180 : HeroX + 180));
            g.Y = floorY - 70;
            g.Vx = 0; g.Vy = -4f;
            g.FacingRight = g.X < HeroX;
            g.Speech = HeroCatalog.Get(pid).Greeting;
            DuoSpeechLife = 2.2f;
            DuoWalking = false; DuoModeTicks = 110;
            DuoPartner = g;
            SoundSynth.PlayArrival(pid);
            BanterCooldown = 110;
        }

        public void TriggerBanter()
        {
            if (DuoPartner == null) SetDuoPref("auto");
            if (DuoPartner == null) return;
            string l1, l2;
            HeroCatalog.GetBanter(HeroId, DuoPartnerId, out l1, out l2);
            FacingRight = DuoPartner.X >= HeroX;
            DuoPartner.FacingRight = HeroX >= DuoPartner.X;
            ShowSpeech(l1, 2.5f);
            DuoPartner.Speech = l2;
            DuoSpeechLife = 3.2f;
            DuoPartner.Vy = -5f;
            BanterCooldown = 680;
            SoundSynth.PlayBounce();
        }

        public void ShowSpeech(string text, float sec)
        {
            SpeechText = text;
            SpeechLife = sec;
        }

        public void ClearPerch()
        {
            PerchedHwnd = IntPtr.Zero;
        }

        private WindowLedge ActiveLedge()
        {
            if (!PerchEnabled || PerchedHwnd == IntPtr.Zero) return null;
            for (int i = 0; i < Ledges.Count; i++)
                if (Ledges[i].Hwnd == PerchedHwnd) return Ledges[i];
            return null;
        }

        public void StartWindowHop()
        {
            Ledges = Win32Windows.GetVisibleLedges(this.Handle, Screen.PrimaryScreen.WorkingArea, SpriteSize);
            if (!PerchEnabled || Ledges.Count == 0)
            {
                ShowSpeech("Open a window to perch on!", 2.0f);
                return;
            }
            WindowLedge target = null;
            for (int i = 0; i < Ledges.Count; i++)
                if (Ledges[i].Hwnd != PerchedHwnd) { target = Ledges[i]; break; }
            if (target == null) target = Ledges[0];

            ClearPerch();
            float destX = target.MinX + (float)Rng.NextDouble() * Math.Max(1f, (target.MaxX - SpriteSize) - target.MinX);
            float destY = target.Y - SpriteSize + 4;
            float frames = 34f, g = 0.42f;
            HeroVx = Math.Max(-14f, Math.Min(14f, (destX - HeroX) / frames));
            float needVy = ((destY - HeroY) - 0.5f * g * frames * frames) / frames;
            HeroVy = Math.Max(-16.5f, Math.Min(-6.5f, needVy - 1.5f));
            FacingRight = destX >= HeroX;
            ScaleX = 0.8f; ScaleY = 1.25f;
            ShowSpeech("Hopping to " + target.Title + "!", 1.8f);
            Mode = "toss";
            SoundSynth.PlayBounce();
        }

        public void UnleashPower()
        {
            ClearPerch();
            HeroAlpha = 1f;
            ScaleX = 0.82f; ScaleY = 1.26f;
            HeroProfile prof = HeroCatalog.Get(HeroId);
            ShowSpeech(prof.PowerLine, 2.0f);
            SoundSynth.PlayArrival(HeroId);

            if (HeroId == "cap")
            {
                Mode = "shield"; ModeTicks = 170;
                bool goR = HeroX < Width * 0.55f;
                FacingRight = goR;
                Projectile pr = new Projectile();
                pr.X = HeroX + (goR ? SpriteSize : 0); pr.Y = HeroY + SpriteSize * 0.5f;
                pr.Vx = goR ? 12.5f : -12.5f; pr.Vy = -1.6f; pr.Kind = "shield"; pr.BouncesLeft = 2; pr.Life = 220;
                Projectiles.Add(pr);
            }
            else if (HeroId == "hulk")
            {
                Mode = "hulk";
                bool goR = HeroX < Width * 0.5f; FacingRight = goR;
                HeroVx = goR ? 5.2f : -5.2f; HeroVy = -14.5f;
            }
            else if (HeroId == "strange")
            {
                Mode = "portal"; ModeTicks = 84; DidTeleport = false;
                TargetX = HeroX < Width * 0.5f ? (float)(Width * 0.62) : 120f;
                TargetY = (float)(Height * 0.35);
                Portals.Clear();
                Portal p1 = new Portal(); p1.Cx = HeroX + SpriteSize / 2f; p1.Cy = HeroY + SpriteSize / 2f; p1.Radius = SpriteSize * 0.55f; p1.Life = 90;
                Portal p2 = new Portal(); p2.Cx = TargetX + SpriteSize / 2f; p2.Cy = TargetY + SpriteSize / 2f; p2.Radius = SpriteSize * 0.55f; p2.Life = 110;
                Portals.Add(p1); Portals.Add(p2);
            }
            else if (HeroId == "doom")
            {
                Mode = "doom"; ModeTicks = 200;
                TargetX = 120 + (float)Rng.NextDouble() * Math.Max(100, Width - 320);
                TargetY = 100 + (float)Rng.NextDouble() * Math.Max(80, Height * 0.42f);
            }
            else if (HeroId == "scarlet")
            {
                Mode = "scarlet"; ModeTicks = 190;
                TargetX = 120 + (float)Rng.NextDouble() * Math.Max(100, Width - 320);
                TargetY = 100 + (float)Rng.NextDouble() * Math.Max(80, Height * 0.45f);
            }
            else if (HeroId == "spidey")
            {
                Mode = "swing"; ModeTicks = 140;
                bool goR = HeroX < Width * 0.5f; FacingRight = goR;
                WebAnchorX = Math.Max(160, Math.Min(Width - 160, HeroX + (goR ? 220 : -220)));
                SwingAngle = goR ? -0.95f : 0.95f;
            }
            else if (HeroId == "iron")
            {
                Mode = "fly"; ModeTicks = 200;
                TargetX = 120 + (float)Rng.NextDouble() * Math.Max(100, Width - 320);
                TargetY = 90 + (float)Rng.NextDouble() * Math.Max(80, Height * 0.45f);
            }
            else if (HeroId == "hawkeye")
            {
                Mode = "shield"; ModeTicks = 75;
                bool goR = HeroX < Width * 0.55f; FacingRight = goR;
                Projectile pr = new Projectile();
                pr.X = HeroX + SpriteSize / 2f; pr.Y = HeroY + 36;
                pr.Vx = goR ? 14f : -14f; pr.Vy = -2.5f; pr.Kind = "arrow"; pr.Life = 46;
                Projectiles.Add(pr);
            }
            else
            {
                Mode = "dash"; ModeTicks = 120;
                TargetX = 100 + (float)Rng.NextDouble() * Math.Max(100, Width - 280);
                TargetY = 120 + (float)Rng.NextDouble() * Math.Max(80, Height - 260);
            }
        }

        public void TriggerAssemble()
        {
            Guests.Clear();
            float floorY = Height - SpriteSize - 8;
            List<HeroProfile> pool = new List<HeroProfile>();
            for (int i = 0; i < HeroCatalog.All.Length; i++)
                if (HeroCatalog.All[i].Id != HeroId && HeroCatalog.All[i].Id != "custom")
                    pool.Add(HeroCatalog.All[i]);

            for (int k = 0; k < 3 && pool.Count > 0; k++)
            {
                int idx = Rng.Next(pool.Count);
                HeroProfile hp = pool[idx];
                pool.RemoveAt(idx);
                SpritePack sp = GetPack(hp.Id);
                if (sp == null) continue;
                bool fromLeft = (k % 2 == 0);
                GuestActor g = new GuestActor();
                g.Pack = sp;
                g.X = fromLeft ? -90 - k * 40 : Width + 20 + k * 40;
                g.Y = floorY - 60 - k * 25;
                g.Vx = fromLeft ? 5.2f : -5.2f;
                g.Vy = -4f;
                g.FacingRight = fromLeft;
                g.Speech = hp.Greeting;
                g.LifeTicks = 380;
                Guests.Add(g);
            }
            ShowSpeech(HeroId == "doom" ? "DOOM SUMMONS ALL!" : "AVENGERS, ASSEMBLE!", 3.0f);
            SoundSynth.PlayCelebrate();
        }

        public void StartSledDemo(BuddyReminder rem)
        {
            ClearPerch();
            ActiveReminder = rem;
            rem.Delivered = true;
            HeroX = Width + 10;
            HeroY = Height - SpriteSize - 8;
            FacingRight = true;
            Mode = "sled";
        }

        public void StartStretchWalk()
        {
            ClearPerch();
            HeroX = -160;
            HeroY = Height - SpriteSize - 8;
            FacingRight = true;
            Mode = "stretch";
            ShowSpeech("TIME TO STRETCH!", 2.5f);
            SoundSynth.PlayArrival(HeroId);
        }

        private void SpawnBurst(float x, float y, Color col, int n, string kind)
        {
            for (int i = 0; i < n; i++)
            {
                Particle p = new Particle();
                p.X = x + (float)(Rng.NextDouble() * 24 - 12);
                p.Y = y + (float)(Rng.NextDouble() * 16 - 8);
                p.Vx = (float)(Rng.NextDouble() * 5.0 - 2.5);
                p.Vy = (float)(Rng.NextDouble() * -4.0 - 0.8);
                p.Life = 1f; p.Decay = 0.03f; p.Size = 4f; p.Kind = kind; p.Col = col;
                Particles.Add(p);
            }
        }

        private void OnSchedulerTick(object sender, EventArgs e)
        {
            DateTime now = DateTime.Now;
            if (Mode == "idle" || Mode == "walk" || Mode == "chase")
            {
                for (int i = 0; i < Reminders.Count; i++)
                {
                    if (!Reminders[i].Done && !Reminders[i].Delivered && Reminders[i].DueAt <= now)
                    {
                        StartSledDemo(Reminders[i]);
                        break;
                    }
                }
            }
        }

        private void OnPhysicsTick(object sender, EventArgs e)
        {
            TickCount++;
            if (TickCount % 6 == 0) SpriteFrame++;
            if (TickCount % 15 == 0 && PerchEnabled)
                Ledges = Win32Windows.GetVisibleLedges(this.Handle, Screen.PrimaryScreen.WorkingArea, SpriteSize);

            ScaleX += (1f - ScaleX) * 0.18f;
            ScaleY += (1f - ScaleY) * 0.18f;
            if (SpeechLife > 0) { SpeechLife -= 1f / 60f; if (SpeechLife <= 0) SpeechText = null; }

            float floorY = Height - SpriteSize - 8;

            for (int i = Particles.Count - 1; i >= 0; i--)
            {
                Particles[i].X += Particles[i].Vx;
                Particles[i].Y += Particles[i].Vy;
                Particles[i].Life -= Particles[i].Decay;
                if (Particles[i].Life <= 0) Particles.RemoveAt(i);
            }
            for (int i = Shockwaves.Count - 1; i >= 0; i--)
            {
                Shockwaves[i].Radius += 5.5f;
                if (Shockwaves[i].Radius >= Shockwaves[i].MaxRadius) Shockwaves.RemoveAt(i);
            }
            for (int i = Portals.Count - 1; i >= 0; i--)
            {
                Portals[i].Life--;
                if (Portals[i].Life <= 0) Portals.RemoveAt(i);
            }
            for (int i = Projectiles.Count - 1; i >= 0; i--)
            {
                Projectile pr = Projectiles[i];
                pr.X += pr.Vx; pr.Y += pr.Vy; pr.Life--;
                if (pr.Kind == "shield")
                {
                    if (!pr.Returning)
                    {
                        if (pr.X < 20 || pr.X > Width - 20)
                        {
                            pr.Vx = -pr.Vx; pr.BouncesLeft--;
                            SpawnBurst(pr.X, pr.Y, Color.White, 8, "spark");
                            SoundSynth.PlayArrival("cap");
                            if (pr.BouncesLeft <= 0) pr.Returning = true;
                        }
                    }
                    else
                    {
                        float dx = (HeroX + SpriteSize / 2f) - pr.X;
                        float dy = (HeroY + SpriteSize / 2f) - pr.Y;
                        float d = (float)Math.Max(1.0, Math.Sqrt(dx * dx + dy * dy));
                        pr.Vx = (dx / d) * 15f; pr.Vy = (dy / d) * 15f;
                        if (d < 24) { Projectiles.RemoveAt(i); continue; }
                    }
                }
                else if (pr.Kind == "arrow" && (pr.Life <= 1 || pr.X < 20 || pr.X > Width - 20))
                {
                    SpawnBurst(pr.X, pr.Y, Color.MediumPurple, 14, "spark");
                    Projectiles.RemoveAt(i); continue;
                }
                if (pr.Life <= 0) Projectiles.RemoveAt(i);
            }
            for (int i = Guests.Count - 1; i >= 0; i--)
            {
                GuestActor g = Guests[i];
                g.X += g.Vx; g.Vy += 0.42f; g.Y += g.Vy;
                if (g.Y >= floorY) { g.Y = floorY; g.Vy = Rng.Next(2) == 0 ? -6.5f : 0f; }
                if (g.X < 30 && g.Vx < 0) { g.Vx = Math.Abs(g.Vx); g.FacingRight = true; }
                if (g.X > Width - SpriteSize - 30 && g.Vx > 0) { g.Vx = -Math.Abs(g.Vx); g.FacingRight = false; }
                g.LifeTicks--;
                if (g.LifeTicks <= 0) Guests.RemoveAt(i);
            }

            if (DuoPartner != null)
            {
                if (DuoSpeechLife > 0) { DuoSpeechLife -= 1f / 60f; if (DuoSpeechLife <= 0) DuoPartner.Speech = null; }
                DuoPartner.Vy += 0.44f; DuoPartner.Y += DuoPartner.Vy;
                if (DuoPartner.Y >= floorY) { DuoPartner.Y = floorY; DuoPartner.Vy = 0; }
                if (DuoWalking)
                {
                    DuoPartner.X += DuoPartner.Vx;
                    if (DuoPartner.X < 24) { DuoPartner.X = 24; DuoPartner.Vx = Math.Abs(DuoPartner.Vx); DuoPartner.FacingRight = true; }
                    if (DuoPartner.X > Width - SpriteSize - 24) { DuoPartner.X = Width - SpriteSize - 24; DuoPartner.Vx = -Math.Abs(DuoPartner.Vx); DuoPartner.FacingRight = false; }
                }
                DuoModeTicks--;
                if (DuoModeTicks <= 0)
                {
                    DuoWalking = !DuoWalking;
                    if (DuoWalking)
                    {
                        bool goR = Math.Abs(HeroX - DuoPartner.X) > 220 ? (HeroX > DuoPartner.X) : (Rng.Next(2) == 0);
                        DuoPartner.FacingRight = goR;
                        DuoPartner.Vx = goR ? 1.8f : -1.8f;
                    }
                    DuoModeTicks = 130 + Rng.Next(80);
                }
                if (BanterCooldown > 0) BanterCooldown--;
                else if (Math.Abs(DuoPartner.X - HeroX) < 260 && SpeechText == null && DuoPartner.Speech == null)
                    TriggerBanter();
            }

            if (Mode == "idle")
            {
                WindowLedge l = ActiveLedge();
                if (l != null)
                {
                    HeroY = l.Y - SpriteSize + 4;
                    float maxX = Math.Max(l.MinX, l.MaxX - SpriteSize);
                    HeroX = Math.Max(l.MinX, Math.Min(maxX, l.MinX + PerchedOffsetX));
                }
                else if (PerchedHwnd != IntPtr.Zero)
                {
                    ClearPerch(); HeroVy = 1.2f; Mode = "toss"; ShowSpeech("Whoa!", 1.2f);
                }
                else if (HeroY < floorY)
                {
                    HeroVy += 0.5f; HeroY = Math.Min(floorY, HeroY + HeroVy);
                    if (HeroY >= floorY) HeroVy = 0;
                }
                ModeTicks--;
                if (ModeTicks <= 0)
                {
                    if (ChaseCursor) Mode = "chase";
                    else
                    {
                        int r = Rng.Next(100);
                        if (PerchEnabled && Ledges.Count > 0 && r < 28) StartWindowHop();
                        else if (r < 68) UnleashPower();
                        else { Mode = "walk"; FacingRight = HeroX < Width * 0.5f; HeroVx = FacingRight ? 1.8f : -1.8f; ModeTicks = 170; }
                    }
                }
            }
            else if (Mode == "chase")
            {
                if (!ChaseCursor) { Mode = "idle"; ModeTicks = 140; }
                else
                {
                    Point cp = PointToClient(Cursor.Position);
                    float dx = (cp.X - SpriteSize / 2f) - HeroX;
                    FacingRight = dx >= 0;
                    if (Math.Abs(dx) > 36) HeroX += Math.Max(-5.5f, Math.Min(5.5f, dx * 0.09f));
                    if (HeroY < floorY) { HeroVy += 0.5f; HeroY = Math.Min(floorY, HeroY + HeroVy); }
                }
            }
            else if (Mode == "walk")
            {
                WindowLedge l = ActiveLedge();
                HeroX += HeroVx;
                if (l != null)
                {
                    HeroY = l.Y - SpriteSize + 4;
                    float maxX = Math.Max(l.MinX, l.MaxX - SpriteSize);
                    if (HeroX <= l.MinX) { HeroX = l.MinX; HeroVx = Math.Abs(HeroVx); FacingRight = true; }
                    if (HeroX >= maxX) { HeroX = maxX; HeroVx = -Math.Abs(HeroVx); FacingRight = false; }
                    PerchedOffsetX = HeroX - l.MinX;
                }
                else
                {
                    HeroY = floorY;
                    if (HeroX < 20) { HeroX = 20; HeroVx = Math.Abs(HeroVx); FacingRight = true; }
                    if (HeroX > Width - SpriteSize - 20) { HeroX = Width - SpriteSize - 20; HeroVx = -Math.Abs(HeroVx); FacingRight = false; }
                }
                ModeTicks--;
                if (ModeTicks <= 0) { Mode = "idle"; ModeTicks = 160; }
            }
            else if (Mode == "toss")
            {
                float prevFeet = HeroY + SpriteSize - 4;
                HeroVy += 0.42f; HeroX += HeroVx; HeroY += HeroVy;
                if (HeroX < 10) { HeroX = 10; HeroVx = Math.Abs(HeroVx) * 0.6f; FacingRight = true; SoundSynth.PlayBounce(); }
                if (HeroX > Width - SpriteSize - 10) { HeroX = Width - SpriteSize - 10; HeroVx = -Math.Abs(HeroVx) * 0.6f; FacingRight = false; SoundSynth.PlayBounce(); }

                if (PerchEnabled && HeroVy > 0 && ActiveReminder == null)
                {
                    float newFeet = HeroY + SpriteSize - 4;
                    float footX = HeroX + SpriteSize * 0.5f;
                    for (int i = 0; i < Ledges.Count; i++)
                    {
                        WindowLedge l = Ledges[i];
                        if (footX >= l.MinX + 6 && footX <= l.MaxX - 6 && prevFeet <= l.Y + 12 && newFeet >= l.Y)
                        {
                            PerchedHwnd = l.Hwnd;
                            HeroY = l.Y - SpriteSize + 4;
                            HeroX = Math.Max(l.MinX, Math.Min(l.MaxX - SpriteSize, HeroX));
                            PerchedOffsetX = HeroX - l.MinX;
                            HeroVx = 0; HeroVy = 0;
                            ScaleX = 1.24f; ScaleY = 0.78f;
                            ShowSpeech("Perched on " + l.Title + "!", 1.8f);
                            SpawnBurst(HeroX + SpriteSize / 2f, l.Y, Color.White, 6, "dust");
                            SoundSynth.PlayBounce();
                            Mode = ChaseCursor ? "chase" : "idle"; ModeTicks = 190;
                            goto DoneSwitch;
                        }
                    }
                }
                if (HeroY >= floorY)
                {
                    HeroY = floorY;
                    if (Math.Abs(HeroVy) > 3.5f) { HeroVy = -HeroVy * 0.36f; HeroVx *= 0.68f; ScaleX = 1.26f; ScaleY = 0.74f; SoundSynth.PlayBounce(); }
                    else { HeroVx = 0; HeroVy = 0; Mode = ChaseCursor ? "chase" : "idle"; ModeTicks = 160; }
                }
            }
            else if (Mode == "hulk")
            {
                HeroVy += 0.52f; HeroX = Math.Max(16, Math.Min(Width - SpriteSize - 16, HeroX + HeroVx)); HeroY += HeroVy;
                if (HeroY >= floorY && HeroVy > 0)
                {
                    HeroY = floorY; HeroVx = 0; HeroVy = 0; ScaleX = 1.4f; ScaleY = 0.62f;
                    Shockwave sw = new Shockwave(); sw.Cx = HeroX + SpriteSize / 2f; sw.Cy = floorY + SpriteSize - 6; sw.Radius = 16; sw.MaxRadius = 175; sw.Col = Color.LimeGreen;
                    Shockwaves.Add(sw);
                    SpawnBurst(HeroX + SpriteSize / 2f, floorY + SpriteSize, Color.LimeGreen, 14, "dust");
                    SoundSynth.PlayArrival("hulk");
                    Mode = "idle"; ModeTicks = 170;
                }
            }
            else if (Mode == "portal")
            {
                ModeTicks--;
                if (ModeTicks > 45) HeroAlpha = Math.Max(0f, HeroAlpha - 0.06f);
                else if (!DidTeleport) { DidTeleport = true; HeroX = TargetX; HeroY = TargetY; SoundSynth.PlayArrival("strange"); }
                else HeroAlpha = Math.Min(1f, HeroAlpha + 0.08f);
                if (ModeTicks <= 0) { HeroAlpha = 1f; HeroVx = 0; HeroVy = 0.8f; Mode = "toss"; }
            }
            else if (Mode == "fly" || Mode == "doom" || Mode == "scarlet" || Mode == "dash")
            {
                float dx = TargetX - HeroX, dy = TargetY - HeroY;
                float spd = Mode == "dash" ? 0.07f : 0.036f;
                HeroX += dx * spd; HeroY += dy * spd + (float)Math.Sin(TickCount * 0.1) * 0.8f;
                FacingRight = dx >= 0;
                if (TickCount % 3 == 0)
                    SpawnBurst(HeroX + SpriteSize / 2f, HeroY + SpriteSize * 0.7f, HeroCatalog.Get(HeroId).Accent, 1, "spark");
                if (Mode == "doom" && TickCount % 36 == 0)
                {
                    Projectile b = new Projectile();
                    b.X = HeroX + SpriteSize / 2f; b.Y = HeroY + SpriteSize / 2f;
                    b.Vx = FacingRight ? 10f : -10f; b.Vy = 0.5f; b.Kind = "doombolt"; b.Life = 45;
                    Projectiles.Add(b);
                }
                ModeTicks--;
                if (ModeTicks <= 0) { HeroVx = 0; HeroVy = 1f; Mode = "toss"; }
            }
            else if (Mode == "swing")
            {
                float dir = FacingRight ? 1f : -1f;
                SwingAngle += dir * 0.022f;
                HeroX = WebAnchorX + (float)Math.Sin(SwingAngle) * 260f - SpriteSize / 2f;
                HeroY = (float)Math.Cos(SwingAngle) * 260f - SpriteSize / 2f;
                ModeTicks--;
                if (ModeTicks <= 0 || Math.Abs(SwingAngle) > 1.2f) { HeroVx = dir * 4.5f; HeroVy = -3f; Mode = "toss"; }
            }
            else if (Mode == "shield")
            {
                ModeTicks--;
                if (ModeTicks <= 0 && Projectiles.Count == 0) { Mode = "idle"; ModeTicks = 150; }
            }
            else if (Mode == "sled")
            {
                HeroY = floorY; HeroX -= 4.2f;
                if (HeroX <= Width - SpriteSize - 210)
                {
                    Mode = "hold";
                    ShowSpeech(ActiveReminder != null ? ActiveReminder.Text + " (Click me!)" : "Reminder!", 8f);
                    SoundSynth.PlayArrival(HeroId);
                }
            }
            else if (Mode == "stretch")
            {
                HeroY = floorY; HeroX += 2.8f;
                if (HeroX > Width + 40) { HeroX = Width - 180; Mode = "idle"; ModeTicks = 180; }
            }

        DoneSwitch:
            Invalidate();
        }

        protected override void OnPaint(PaintEventArgs e)
        {
            Graphics g = e.Graphics;
            g.InterpolationMode = InterpolationMode.NearestNeighbor;
            g.PixelOffsetMode = PixelOffsetMode.Half;
            g.SmoothingMode = SmoothingMode.None;

            // Portals
            for (int i = 0; i < Portals.Count; i++)
            {
                Portal p = Portals[i];
                using (Pen pen = new Pen(Color.Orange, 4f))
                    g.DrawEllipse(pen, p.Cx - p.Radius * 0.7f, p.Cy - p.Radius, p.Radius * 1.4f, p.Radius * 2f);
            }
            // Shockwaves
            for (int i = 0; i < Shockwaves.Count; i++)
            {
                Shockwave sw = Shockwaves[i];
                using (Pen pen = new Pen(sw.Col, 4f))
                    g.DrawEllipse(pen, sw.Cx - sw.Radius, sw.Cy - sw.Radius * 0.42f, sw.Radius * 2f, sw.Radius * 0.84f);
            }
            // Web line
            if (Mode == "swing")
            {
                using (Pen wp = new Pen(Color.White, 3f))
                    g.DrawLine(wp, WebAnchorX, 0, HeroX + SpriteSize / 2f, HeroY + 20);
            }
            // Doom Forcefield
            if (Mode == "doom")
            {
                float r = SpriteSize * 0.58f;
                using (Pen dp = new Pen(Color.SpringGreen, 3f))
                    g.DrawEllipse(dp, HeroX + SpriteSize / 2f - r, HeroY + SpriteSize / 2f - r, r * 2f, r * 2f);
            }
            // Duo Partner
            if (DuoPartner != null)
            {
                Bitmap dImg = DuoWalking ? DuoPartner.Pack.Walk[SpriteFrame % DuoPartner.Pack.Walk.Count] : DuoPartner.Pack.Idle;
                DrawSprite(g, dImg, DuoPartner.X, DuoPartner.Y, DuoPartner.FacingRight, 1f, 1f);
                if (!string.IsNullOrEmpty(DuoPartner.Speech)) DrawBubble(g, DuoPartner.Speech, DuoPartner.X, DuoPartner.Y);
            }
            // Guest Squad
            for (int i = 0; i < Guests.Count; i++)
            {
                GuestActor ga = Guests[i];
                Bitmap gImg = ga.Pack.Walk[SpriteFrame % ga.Pack.Walk.Count];
                DrawSprite(g, gImg, ga.X, ga.Y, ga.FacingRight, 1f, 1f);
                if (!string.IsNullOrEmpty(ga.Speech)) DrawBubble(g, ga.Speech, ga.X, ga.Y);
            }
            // Main Hero
            if (ActivePack != null && HeroAlpha > 0.1f)
            {
                Bitmap img = ActivePack.Idle;
                if (Mode == "walk" || Mode == "chase" || Mode == "sled" || Mode == "stretch" || Mode == "fly" || Mode == "doom" || Mode == "scarlet" || Mode == "dash" || Mode == "swing" || Mode == "hulk")
                    img = ActivePack.Walk[SpriteFrame % ActivePack.Walk.Count];
                else if (Mode == "hold") img = ActivePack.Hold;
                else if (Mode == "celebrate") img = ActivePack.Celebrate;
                else if (Mode == "pat")
                {
                    if (PatStage == 0) img = ActivePack.PatWag[SpriteFrame % ActivePack.PatWag.Count];
                    else if (PatStage == 1) img = ActivePack.PatHappy[SpriteFrame % ActivePack.PatHappy.Count];
                    else if (PatStage == 2) img = ActivePack.PatTilt[SpriteFrame % ActivePack.PatTilt.Count];
                    else if (PatStage == 3) img = ActivePack.PatPaw[SpriteFrame % ActivePack.PatPaw.Count];
                    else img = ActivePack.PatBelly[SpriteFrame % ActivePack.PatBelly.Count];
                }
                DrawSprite(g, img, HeroX, HeroY, FacingRight, ScaleX, ScaleY);
            }
            // Scarlet Chaos Orbs
            if (Mode == "scarlet")
            {
                for (int k = 0; k < 3; k++)
                {
                    double ang = TickCount * 0.11 + k * (Math.PI * 2.0 / 3.0);
                    float ox = HeroX + SpriteSize / 2f + (float)Math.Cos(ang) * (SpriteSize * 0.56f);
                    float oy = HeroY + SpriteSize * 0.5f + (float)Math.Sin(ang) * 14f;
                    g.FillRectangle(Brushes.DeepPink, ox - 6, oy - 6, 12, 12);
                    g.FillRectangle(Brushes.White, ox - 2, oy - 2, 4, 4);
                }
            }
            // Projectiles
            for (int i = 0; i < Projectiles.Count; i++)
            {
                Projectile pr = Projectiles[i];
                if (pr.Kind == "shield")
                {
                    g.FillEllipse(Brushes.Crimson, pr.X - 16, pr.Y - 16, 32, 32);
                    g.FillEllipse(Brushes.White, pr.X - 11, pr.Y - 11, 22, 22);
                    g.FillEllipse(Brushes.Crimson, pr.X - 7, pr.Y - 7, 14, 14);
                    g.FillEllipse(Brushes.RoyalBlue, pr.X - 4, pr.Y - 4, 8, 8);
                }
                else if (pr.Kind == "arrow")
                {
                    g.FillRectangle(Brushes.MediumPurple, pr.X - 12, pr.Y - 2, 24, 4);
                }
                else
                {
                    g.FillRectangle(Brushes.SpringGreen, pr.X - 6, pr.Y - 6, 12, 12);
                }
            }
            // Particles
            for (int i = 0; i < Particles.Count; i++)
            {
                Particle p = Particles[i];
                using (SolidBrush br = new SolidBrush(p.Col))
                    g.FillRectangle(br, p.X, p.Y, p.Size, p.Size);
            }
            // Patting 5-heart bar
            if (PatStage >= 0)
            {
                float sx = HeroX + (SpriteSize - 60) / 2f;
                float sy = Math.Max(12, HeroY - 20);
                for (int k = 0; k < 5; k++)
                {
                    Brush b = k <= PatStage ? Brushes.HotPink : Brushes.DimGray;
                    g.FillRectangle(b, sx + k * 14, sy, 8, 8);
                }
            }
            // Speech bubble
            if (!string.IsNullOrEmpty(SpeechText))
                DrawBubble(g, SpeechText, HeroX, HeroY);
        }

        private void DrawSprite(Graphics g, Bitmap bmp, float x, float y, bool faceRight, float sx, float sy)
        {
            float dw = SpriteSize * sx;
            float dh = SpriteSize * sy;
            float dx = x + (SpriteSize - dw) / 2f;
            float dy = y + (SpriteSize - dh);
            if (faceRight)
                g.DrawImage(bmp, dx, dy, dw, dh);
            else
                g.DrawImage(bmp, dx + dw, dy, -dw, dh);
        }

        private void DrawBubble(Graphics g, string text, float hx, float hy)
        {
            using (Font f = new Font("Consolas", 9.5f, FontStyle.Bold))
            {
                SizeF sz = g.MeasureString(text, f);
                float bw = sz.Width + 14, bh = sz.Height + 8;
                float bx = Math.Max(8, Math.Min(Width - bw - 8, hx + SpriteSize / 2f - bw / 2f));
                float by = Math.Max(8, hy - bh - 12);
                g.FillRectangle(Brushes.Black, bx - 2, by - 2, bw + 4, bh + 4);
                using (SolidBrush bg = new SolidBrush(Color.FromArgb(255, 250, 232)))
                    g.FillRectangle(bg, bx, by, bw, bh);
                g.DrawString(text, f, Brushes.Black, bx + 7, by + 4);
            }
        }

        private bool HitHero(Point pt)
        {
            return pt.X >= HeroX - 10 && pt.X <= HeroX + SpriteSize + 10 &&
                   pt.Y >= HeroY - 10 && pt.Y <= HeroY + SpriteSize + 10;
        }

        protected override void OnMouseDown(MouseEventArgs e)
        {
            if (!HitHero(e.Location)) return;
            if (e.Button == MouseButtons.Left)
            {
                if (e.Clicks >= 2) { UnleashPower(); return; }
                ClearPerch();
                Dragging = true; DragMoved = false; LastMouse = e.Location;
                DragVx = 0; DragVy = 0; Mode = "dragged";
            }
            else if (e.Button == MouseButtons.Right)
            {
                RightRubbing = true; LastMouse = e.Location; RubAccum = 12;
                UpdatePat();
            }
        }

        protected override void OnMouseMove(MouseEventArgs e)
        {
            if (Dragging)
            {
                float dx = e.X - LastMouse.X, dy = e.Y - LastMouse.Y;
                if (Math.Abs(dx) + Math.Abs(dy) > 2) DragMoved = true;
                DragVx = dx * 0.7f + DragVx * 0.3f;
                DragVy = dy * 0.7f + DragVy * 0.3f;
                HeroX = Math.Max(8, Math.Min(Width - SpriteSize - 8, HeroX + dx));
                HeroY = Math.Max(8, Math.Min(Height - SpriteSize - 8, HeroY + dy));
                LastMouse = e.Location;
            }
            else if (RightRubbing)
            {
                float d = (float)Math.Sqrt(Math.Pow(e.X - LastMouse.X, 2) + Math.Pow(e.Y - LastMouse.Y, 2));
                LastMouse = e.Location;
                RubAccum += d;
                UpdatePat();
            }
        }

        private void UpdatePat()
        {
            int st = Math.Min(4, (int)(RubAccum / 65f));
            Mode = "pat";
            if (st != PatStage)
            {
                PatStage = st;
                ScaleX = 1.18f; ScaleY = 0.86f;
                SoundSynth.PlayPat(st);
                if (st == 4) ShowSpeech("MAXIMUM BELLY RUB!", 1.8f);
            }
            if (st >= 1 && Rng.Next(4) == 0)
                SpawnBurst(HeroX + SpriteSize / 2f, HeroY + 14, Color.HotPink, 1, "heart");
        }

        protected override void OnMouseUp(MouseEventArgs e)
        {
            if (e.Button == MouseButtons.Left && Dragging)
            {
                Dragging = false;
                if (!DragMoved)
                {
                    if (ActiveReminder != null)
                    {
                        ActiveReminder.Done = true; ActiveReminder = null;
                        PawsCount++;
                        ShowSpeech("Task done! +1 paw", 2.2f);
                        Mode = "celebrate";
                        SoundSynth.PlayCelebrate();
                        if (PanelForm != null && PanelForm.Visible) PanelForm.RefreshUI();
                    }
                    else
                    {
                        ScaleX = 1.24f; ScaleY = 0.78f;
                        ShowSpeech(HeroCatalog.Get(HeroId).Quote, 2.0f);
                        SoundSynth.PlayCelebrate();
                        Mode = "idle"; ModeTicks = 150;
                    }
                }
                else
                {
                    HeroVx = Math.Max(-14f, Math.Min(14f, DragVx * 0.75f));
                    HeroVy = Math.Max(-14f, Math.Min(9f, DragVy * 0.75f));
                    Mode = "toss";
                }
            }
            else if (e.Button == MouseButtons.Right && RightRubbing)
            {
                RightRubbing = false; RubAccum = 0; PatStage = -1;
                Mode = ChaseCursor ? "chase" : "idle"; ModeTicks = 160;
            }
        }
    }

    public class ControlPanelForm : Form
    {
        private readonly HeroOverlayForm OwnerBuddy;
        private TextBox InputBox;
        private Label StatsLbl;
        private Label LoreLbl;
        private ListBox RemList;
        private CheckBox PerchBox;
        private CheckBox ChaseBox;
        private CheckBox SoundBox;

        public ControlPanelForm(HeroOverlayForm buddy)
        {
            OwnerBuddy = buddy;
            Text = "HeroBuddy Control Panel";
            Width = 390; Height = 560;
            FormBorderStyle = FormBorderStyle.FixedToolWindow;
            StartPosition = FormStartPosition.CenterScreen;
            TopMost = true;

            StatsLbl = new Label(); StatsLbl.Left = 14; StatsLbl.Top = 10; StatsLbl.Width = 350;
            StatsLbl.Font = new Font("Segoe UI", 11f, FontStyle.Bold);
            Controls.Add(StatsLbl);

            InputBox = new TextBox(); InputBox.Left = 14; InputBox.Top = 38; InputBox.Width = 270;
            Controls.Add(InputBox);

            Button addBtn = new Button(); addBtn.Text = "Add"; addBtn.Left = 290; addBtn.Top = 36; addBtn.Width = 70;
            addBtn.Click += delegate
            {
                if (!string.IsNullOrWhiteSpace(InputBox.Text))
                {
                    OwnerBuddy.Reminders.Add(PlainWordParser.Parse(InputBox.Text));
                    InputBox.Text = "";
                    RefreshUI();
                }
            };
            Controls.Add(addBtn);

            RemList = new ListBox(); RemList.Left = 14; RemList.Top = 68; RemList.Width = 346; RemList.Height = 68;
            Controls.Add(RemList);

            // 3x4 Avengers + Doctor Doom Roster Grid
            for (int i = 0; i < HeroCatalog.All.Length; i++)
            {
                HeroProfile hp = HeroCatalog.All[i];
                Button b = new Button();
                b.Text = hp.ShortName;
                b.Width = 82; b.Height = 28;
                b.Left = 14 + (i % 4) * 88;
                b.Top = 148 + (i / 4) * 34;
                string cid = hp.Id;
                b.Click += delegate { OwnerBuddy.SwitchHero(cid, true); RefreshUI(); };
                Controls.Add(b);
            }

            LoreLbl = new Label(); LoreLbl.Left = 14; LoreLbl.Top = 256; LoreLbl.Width = 346; LoreLbl.Height = 40;
            LoreLbl.Font = new Font("Segoe UI", 9f, FontStyle.Italic);
            Controls.Add(LoreLbl);

            PerchBox = new CheckBox(); PerchBox.Text = "Perch on Windows"; PerchBox.Left = 14; PerchBox.Top = 304; PerchBox.Width = 155;
            PerchBox.CheckedChanged += delegate { OwnerBuddy.PerchEnabled = PerchBox.Checked; if (!PerchBox.Checked) OwnerBuddy.ClearPerch(); };
            Controls.Add(PerchBox);

            ChaseBox = new CheckBox(); ChaseBox.Text = "Chase Cursor"; ChaseBox.Left = 180; ChaseBox.Top = 304; ChaseBox.Width = 150;
            ChaseBox.CheckedChanged += delegate { OwnerBuddy.ChaseCursor = ChaseBox.Checked; };
            Controls.Add(ChaseBox);

            SoundBox = new CheckBox(); SoundBox.Text = "Synthesized Sound"; SoundBox.Left = 14; SoundBox.Top = 332; SoundBox.Width = 155;
            SoundBox.CheckedChanged += delegate { SoundSynth.Enabled = SoundBox.Checked; };
            Controls.Add(SoundBox);

            Button duoBtn = new Button(); duoBtn.Text = "Duo / Rival Banter!"; duoBtn.Left = 180; duoBtn.Top = 329; duoBtn.Width = 180; duoBtn.Height = 26;
            duoBtn.Click += delegate { if (string.IsNullOrEmpty(OwnerBuddy.DuoPref)) OwnerBuddy.SetDuoPref("auto"); else OwnerBuddy.TriggerBanter(); };
            Controls.Add(duoBtn);

            Button powBtn = new Button(); powBtn.Text = "Unleash Hero Power!"; powBtn.Left = 14; powBtn.Top = 368; powBtn.Width = 168; powBtn.Height = 32;
            powBtn.Click += delegate { OwnerBuddy.UnleashPower(); };
            Controls.Add(powBtn);

            Button asmBtn = new Button(); asmBtn.Text = "Avengers Assemble!"; asmBtn.Left = 192; asmBtn.Top = 368; asmBtn.Width = 168; asmBtn.Height = 32;
            asmBtn.Click += delegate { OwnerBuddy.TriggerAssemble(); };
            Controls.Add(asmBtn);

            Button hopBtn = new Button(); hopBtn.Text = "Hop to Window"; hopBtn.Left = 14; hopBtn.Top = 408; hopBtn.Width = 110; hopBtn.Height = 28;
            hopBtn.Click += delegate { OwnerBuddy.StartWindowHop(); };
            Controls.Add(hopBtn);

            Button sledBtn = new Button(); sledBtn.Text = "Demo Sled"; sledBtn.Left = 132; sledBtn.Top = 408; sledBtn.Width = 110; sledBtn.Height = 28;
            sledBtn.Click += delegate { BuddyReminder r = PlainWordParser.Parse("Drink water now!"); OwnerBuddy.Reminders.Add(r); OwnerBuddy.StartSledDemo(r); };
            Controls.Add(sledBtn);

            Button strBtn = new Button(); strBtn.Text = "Stretch Walk"; strBtn.Left = 250; strBtn.Top = 408; strBtn.Width = 110; strBtn.Height = 28;
            strBtn.Click += delegate { OwnerBuddy.StartStretchWalk(); };
            Controls.Add(strBtn);

            Button quitBtn = new Button(); quitBtn.Text = "Quit HeroBuddy"; quitBtn.Left = 14; quitBtn.Top = 452; quitBtn.Width = 346; quitBtn.Height = 30;
            quitBtn.Click += delegate { Application.Exit(); };
            Controls.Add(quitBtn);

            FormClosing += delegate(object s, FormClosingEventArgs e)
            {
                if (e.CloseReason == CloseReason.UserClosing) { e.Cancel = true; Hide(); }
            };
        }

        public void RefreshUI()
        {
            HeroProfile hp = HeroCatalog.Get(OwnerBuddy.HeroId);
            StatsLbl.Text = "HeroBuddy (" + hp.FullName + ")  |  Wins: " + OwnerBuddy.PawsCount;
            LoreLbl.Text = hp.FullName + " (" + hp.RealName + ") — \"" + hp.Quote + "\"";
            PerchBox.Checked = OwnerBuddy.PerchEnabled;
            ChaseBox.Checked = OwnerBuddy.ChaseCursor;
            SoundBox.Checked = SoundSynth.Enabled;
            RemList.Items.Clear();
            for (int i = 0; i < OwnerBuddy.Reminders.Count; i++)
            {
                BuddyReminder r = OwnerBuddy.Reminders[i];
                if (!r.Done) RemList.Items.Add(r.Text + " (" + r.DueAt.ToShortTimeString() + ")");
            }
            if (RemList.Items.Count == 0) RemList.Items.Add("Type above: \"drink water in 20 min\" or \"call mom at 5pm\"");
        }
    }

    static class Program
    {
        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new HeroOverlayForm());
        }
    }
}
