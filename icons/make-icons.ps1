# Draws the icon ideas as small voxel models and saves them next to this file.
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public class Voxel { public double X, Y, Z, S = 1; public Color C; public bool Glow; }

public static class Icons {
    const int N = 1024;
    static Random rnd;

    static Color Mix(Color a, Color b, double t) {
        t = Math.Max(0, Math.Min(1, t));
        return Color.FromArgb((int)(a.R + (b.R - a.R) * t), (int)(a.G + (b.G - a.G) * t), (int)(a.B + (b.B - a.B) * t));
    }
    static Color Shade(Color c, double f) { return f <= 1 ? Mix(Color.Black, c, f) : Mix(c, Color.White, f - 1); }
    static Color Vary(Color c, double amount) { return Shade(c, 1 + (rnd.NextDouble() - 0.5) * amount); }

    static void Glow(Graphics g, double x, double y, double r, Color c, int alpha) {
        using (var p = new GraphicsPath()) {
            p.AddEllipse((float)(x - r), (float)(y - r), (float)(2 * r), (float)(2 * r));
            using (var b = new PathGradientBrush(p)) {
                b.CenterColor = Color.FromArgb(alpha, c);
                b.SurroundColors = new[] { Color.FromArgb(0, c) };
                g.FillPath(b, p);
            }
        }
    }

    static void Save(List<Voxel> v, string file, double unit, double cx, double cy, Color bgTop, Color bgBottom, Color glow, double glowX, double glowY) {
        using (var big = new Bitmap(N, N, PixelFormat.Format32bppArgb))
        using (var g = Graphics.FromImage(big)) {
            g.SmoothingMode = SmoothingMode.AntiAlias;
            g.PixelOffsetMode = PixelOffsetMode.HighQuality;
            using (var clip = new GraphicsPath()) {
                float r = 200;
                clip.AddArc(0, 0, r * 2, r * 2, 180, 90); clip.AddArc(N - r * 2, 0, r * 2, r * 2, 270, 90);
                clip.AddArc(N - r * 2, N - r * 2, r * 2, r * 2, 0, 90); clip.AddArc(0, N - r * 2, r * 2, r * 2, 90, 90);
                clip.CloseFigure();
                using (var b = new LinearGradientBrush(new Rectangle(0, 0, N, N), bgTop, bgBottom, 90f)) g.FillPath(b, clip);
                g.SetClip(clip);
            }
            Glow(g, glowX, glowY, 620, glow, 150);
            v.Sort((p, q) => (p.X + p.Y + p.Z).CompareTo(q.X + q.Y + q.Z));
            double ax = unit * Math.Sqrt(3) / 2, ay = unit / 2;
            Func<double, double, double, PointF> P = (x, y, z) => new PointF((float)(cx + (x - y) * ax), (float)(cy + (x + y) * ay - z * unit));
            foreach (var o in v) {
                double x = o.X, y = o.Y, z = o.Z, s = o.S;
                Face(g, Shade(o.C, o.Glow ? 1.15 : 1.0), P(x, y, z + s), P(x + s, y, z + s), P(x + s, y + s, z + s), P(x, y + s, z + s));
                Face(g, Shade(o.C, o.Glow ? 0.98 : 0.74), P(x, y + s, z + s), P(x + s, y + s, z + s), P(x + s, y + s, z), P(x, y + s, z));
                Face(g, Shade(o.C, o.Glow ? 0.88 : 0.52), P(x + s, y, z + s), P(x + s, y + s, z + s), P(x + s, y + s, z), P(x + s, y, z));
            }
            Glow(g, glowX, glowY, 330, glow, 70);
            using (var small = new Bitmap(512, 512, PixelFormat.Format32bppArgb))
            using (var h = Graphics.FromImage(small)) {
                h.InterpolationMode = InterpolationMode.HighQualityBicubic; h.PixelOffsetMode = PixelOffsetMode.HighQuality;
                h.DrawImage(big, new Rectangle(0, 0, 512, 512));
                small.Save(file, ImageFormat.Png);
            }
        }
    }
    static void Face(Graphics g, Color c, params PointF[] p) {
        using (var b = new SolidBrush(c)) g.FillPolygon(b, p);
        using (var e = new Pen(c, 1.5f)) g.DrawPolygon(e, p);
    }

    static Color Lava(double heat) {
        return heat > 0.5 ? Mix(Color.FromArgb(255, 150, 30), Color.FromArgb(255, 232, 120), (heat - 0.5) * 2) : Mix(Color.FromArgb(214, 52, 20), Color.FromArgb(255, 150, 30), heat * 2);
    }
    static Color Block(int x, int y, int z, int n) {
        int fringe = 1 + ((x * 7 + y * 13) % 5 < 2 ? 1 : 0);
        if (z >= n - fringe) return Vary(Color.FromArgb(104, 184, 66), 0.26);
        return Vary(rnd.Next(7) == 0 ? Color.FromArgb(158, 122, 92) : Color.FromArgb(134, 92, 62), 0.26);
    }

    // The front corner is blown off and the inside glows.
    public static void Shatter(string file) {
        rnd = new Random(11);
        int n = 8; var v = new List<Voxel>();
        for (int x = 0; x < n; x++) for (int y = 0; y < n; y++) for (int z = 0; z < n; z++) {
            double d = Math.Sqrt(Math.Pow(n - x - 0.5, 2) + Math.Pow(n - y - 0.5, 2) + Math.Pow(n - z - 0.5, 2));
            double edge = 5.6 + (rnd.NextDouble() - 0.5) * 1.1;
            if (d < edge) continue;
            bool inside = d < 7.3 && x < n - 1 && y < n - 1 && z < n - 1;
            v.Add(new Voxel { X = x, Y = y, Z = z, C = inside ? Lava(1 - (d - 5) / 2.6) : Block(x, y, z, n), Glow = inside });
        }
        double[,] bits = { { 9.6, 7.6, 10.2, 1.2 }, { 6.2, 9.4, 10.6, 0.9 }, { 8.6, 8.8, 5.6, 0.8 }, { 7.0, 6.4, 13.2, 0.9 }, { 11.4, 5.2, 11.6, 0.7 }, { 5.0, 10.6, 13.0, 0.6 } };
        for (int i = 0; i < bits.GetLength(0); i++)
            v.Add(new Voxel { X = bits[i, 0], Y = bits[i, 1], Z = bits[i, 2], S = bits[i, 3], C = i % 3 == 0 ? Vary(Color.FromArgb(104, 184, 66), 0.2) : i % 3 == 1 ? Vary(Color.FromArgb(134, 92, 62), 0.2) : Lava(0.6), Glow = i % 3 == 2 });
        Save(v, file, 53, 512, 535, Color.FromArgb(38, 30, 52), Color.FromArgb(14, 11, 22), Color.FromArgb(255, 110, 30), 512, 500);
    }

    // One block, split by a jagged glowing crack.
    public static void Split(string file) {
        rnd = new Random(5);
        int n = 8; var v = new List<Voxel>();
        int[] jag = { 0, 1, 1, 0, -1, 0, 1, 0 };
        for (int x = 0; x < n; x++) for (int y = 0; y < n; y++) for (int z = 0; z < n; z++) {
            int side = (x - y) - jag[z] - jag[Math.Min(7, (x + y) / 2)];
            bool crack = side == 0 || side == -1;
            if (crack) { if (x + y < 13 && z < 7 || x + y < 12 && z < 7) v.Add(new Voxel { X = x, Y = y, Z = z, C = Lava(0.35 + rnd.NextDouble() * 0.6), Glow = true }); continue; }
            double push = side > 0 ? 0.55 : -0.55;
            v.Add(new Voxel { X = x + push, Y = y - push, Z = z, C = Block(x, y, z, n) });
        }
        Save(v, file, 55, 512, 515, Color.FromArgb(52, 24, 30), Color.FromArgb(18, 10, 16), Color.FromArgb(255, 90, 30), 512, 520);
    }

    public static void Sheet(string dir, string[] names, string file) {
        using (var b = new Bitmap(1100, 720)) using (var g = Graphics.FromImage(b)) {
            g.Clear(Color.FromArgb(24, 24, 27)); g.InterpolationMode = InterpolationMode.HighQualityBicubic; g.TextRenderingHint = System.Drawing.Text.TextRenderingHint.AntiAlias;
            using (var f = new Font("Segoe UI", 22)) for (int i = 0; i < names.Length; i++) using (var p = Image.FromFile(dir + "\\" + names[i] + ".png")) {
                int x = 40 + i * 530; g.DrawImage(p, x, 40, 480, 480); g.DrawImage(p, x + 380, 550, 96, 96); g.DrawImage(p, x + 310, 582, 40, 40);
                g.DrawString((i + 1) + ". " + names[i], f, Brushes.White, x, 570);
            }
            b.Save(file, ImageFormat.Png);
        }
    }
}
'@
[Icons]::Shatter("$PSScriptRoot\Shatter.png")
[Icons]::Split("$PSScriptRoot\Split.png")
[Icons]::Sheet($PSScriptRoot, @('Split', 'Shatter'), "$PSScriptRoot\options.png")
