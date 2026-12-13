import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

//! Draws an anatomical exercise figure (mirrors render() in
//! tools/motion/motion_model.py; shapes come from FigureShapes.mc).
//!
//! SILHOUETTE (default): every segment is a smooth polygon built from
//! asymmetric half-width profiles (calf bulge behind the tibia, quads vs
//! hamstrings, biceps vs triceps), a torso that follows the spine curve with
//! glute, waist, chest and shoulder-blade contour, a shaped foot (heel, arch,
//! ball, toes), palms, and a head with a jaw so the face direction reads.
//! Rounded joints come from circles spanning both sides of the segment end.
//! Anti-aliasing is switched on where the device supports it.
//! SKELETAL (low detail): 2 px bones with joint dots.
//! NATURAL (default; "X-ray figure" setting off): clothed, skin-toned figure
//! with three-tone shading and the exercise's target muscles; see drawNatural.
//! X-RAY ("X-ray figure" setting on): dark body, light rim, red target.
//!
//! Draw order: props, far limbs (dark grey), torso, head, near limbs (light
//! grey), highlights in green, then range and direction guides. All point
//! buffers are preallocated, so a frame allocates nothing.
class FigureRenderer {

    static const SILHOUETTE = 0;
    static const SKELETAL = 1;

    static const C_NEAR = 0xC9CEC9;
    static const C_FAR = 0x6E7570;
    static const C_PROP = 0x3A423D;

    // "Anatomy X-Ray" style (default): dark body, light rim, red target muscle.
    static const X_BODY = 0x1A1F24;
    static const X_RIM = 0x8FA3B0;
    static const X_FAR_BODY = 0x111418;
    static const X_FAR_RIM = 0x4E5A63;
    static const X_RED = 0xE5484D;
    static const X_FIBRE = 0xFF8A8E;
    static const X_HINT = 0x3C4A55;
    static const X_SCENE = 0x2A3138;
    // draw passes: classic fill, X-ray rim, X-ray fill, X-ray rim+fill per shape
    static const PASS_CLASSIC = 0;
    static const PASS_RIM = 1;
    static const PASS_FILL = 2;
    static const PASS_BOTH = 3;

    static const ARROW_LINE = 0;
    static const ARROW_ARC = 1;
    static const ON_HOLD = 9;
    static const ALL_PARTS = 1023;
    static const NECK_EXTRA = 2.0;   // neck profile reaches into the skull

    hidden var _j as Array;
    hidden var _prof as Array;    // 2 * PROFILE_T points
    hidden var _torso as Array;   // 2 * (TORSO_N + 1) points
    hidden var _foot as Array;    // FOOT_OUTLINE points
    hidden var _tri as Array;     // arrow heads
    hidden var _style as Number = SILHOUETTE;
    // natural style buffers (segment shadow / base / band, torso base / band, hair, waistband)
    hidden var _nA as Array;
    hidden var _nB as Array;
    hidden var _nC as Array;
    hidden var _tB as Array;
    hidden var _tC as Array;
    hidden var _nHair as Array;
    hidden var _nWaist as Array;
    hidden var _tf as Array;      // torso frame per sample: x, y, nx, ny
    hidden var _bT as Array;      // natural bust torso
    hidden var _q4a as Array;
    hidden var _q4b as Array;
    hidden var _q4c as Array;
    hidden var _q8 as Array;

    // per-draw mapping and options
    hidden var _camX = 0.0;
    hidden var _camY = 0.0;
    hidden var _scale = 1.0;
    hidden var _px = 1.0;
    hidden var _cx = 0;
    hidden var _cy = 0;
    hidden var _mirror as Boolean = false;
    hidden var _highlight as Number = 0;
    hidden var _parts as Number = ALL_PARTS;
    hidden var _handBend = 0.0;
    hidden var _xray as Boolean = true;
    hidden var _pass as Number = PASS_CLASSIC;
    hidden var _far as Boolean = false;
    hidden var _ink as Number = C_NEAR;
    hidden var _bustPhase as Number = 0;   // 0 = body silhouette, 1 = arms in front
    hidden var _natural as Boolean = false;
    hidden var _m = 1.0;                  // -1 when mirrored
    hidden var _muscle as Number = 0;     // target muscles (M_* flags)
    hidden var _bare as Boolean = false;  // close-up: bare feet, no contact shadow
    hidden var _legs as Boolean = false;  // front view with legs (def :legs)
    hidden var _lk = 0.0;                 // > 0: fixed depth factor of the leg being drawn
    hidden var _lr = 1.0;                 // radius factor of that leg
    hidden var _floorY = 0.0;             // floor height in figure units
    hidden var _roll = 0.0;               // front view: whole-figure roll (deg) about the pivot (pose[12])
    hidden var _rc = 1.0;
    hidden var _rs = 0.0;
    hidden var _pvX = 0.0;
    hidden var _pvY = 0.0;
    hidden var _fl as Array = new [10];   // front leg: hip, knee, ankle, toe x/y, direction x/y
    hidden var _flc as Array = new [32];  // front leg capsules: 4 x (ax, ay, bx, by, w0, w1, part, ends)

    function initialize() {
        _j = Skeleton.newJointBuffer();
        _prof = points(2 * FigureShapes.PROFILE_T.size());
        _torso = points(2 * (FigureShapes.TORSO_N + 1));
        _foot = points(FigureShapes.FOOT_OUTLINE.size());
        _tri = points(3);
        _nA = points(2 * FigureShapes.PROFILE_T.size());
        _nB = points(2 * FigureShapes.PROFILE_T.size());
        _nC = points(2 * FigureShapes.PROFILE_T.size());
        _tB = points(2 * (FigureShapes.TORSO_N + 1));
        _tC = points(2 * (FigureShapes.TORSO_N + 1));
        _nHair = points(10);
        _nWaist = points(6);
        _tf = new [4 * (FigureShapes.TORSO_N + 1)];
        _bT = points(2 * F_TORSO_Y.size() + 6);
        _q4a = points(4);
        _q4b = points(4);
        _q4c = points(4);
        _q8 = points(8);
    }

    hidden function points(n as Number) as Array {
        var a = new [n];
        for (var i = 0; i < n; i++) {
            a[i] = [0, 0];
        }
        return a;
    }

    function setStyle(style as Number) as Void {
        _style = style;
    }

    function setXray(on as Boolean) as Void {
        _xray = on;
    }

    // ---- ink: every body shape goes through these, so the X-ray style can
    // draw a rim pass and a fill pass without touching the pose code ----
    hidden function ink(dc as Graphics.Dc, c as Number) as Void {
        _ink = c;
        if (_pass == PASS_CLASSIC) {
            dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        }
    }

    hidden function xFill() as Number {
        if (_ink == Theme.GREEN) {
            return X_RED;
        }
        return _far ? X_FAR_BODY : X_BODY;
    }

    hidden function poly(dc as Graphics.Dc, pts as Array) as Void {
        if (_pass == PASS_CLASSIC) {
            dc.fillPolygon(pts);
            return;
        }
        if (_ink == Theme.BG) {
            return;                       // gap outlines are not needed with a rim
        }
        if (_pass != PASS_FILL) {
            dc.setColor(_far ? X_FAR_RIM : X_RIM, Graphics.COLOR_TRANSPARENT);
            dc.setPenWidth(2);
            var n = pts.size();
            for (var i = 0; i < n; i++) {
                var a = pts[i];
                var b = pts[(i + 1) % n];
                dc.drawLine(a[0], a[1], b[0], b[1]);
            }
            dc.setPenWidth(1);
        }
        if (_pass != PASS_RIM) {
            dc.setColor(xFill(), Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(pts);
        }
    }

    hidden function circ(dc as Graphics.Dc, x as Number, y as Number, r as Number) as Void {
        if (_pass == PASS_CLASSIC) {
            dc.fillCircle(x, y, r);
            return;
        }
        if (_ink == Theme.BG) {
            return;
        }
        if (_pass != PASS_FILL) {
            dc.setColor(_far ? X_FAR_RIM : X_RIM, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, r + 1);
        }
        if (_pass != PASS_RIM) {
            dc.setColor(xFill(), Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(x, y, r);
        }
    }

    function sx(x) as Float { return Skeleton.screenX(x, _camX, _scale, _cx, _mirror); }
    function sy(y) as Float { return Skeleton.screenY(y, _camY, _scale, _cy); }
    function jx(j as Number) as Float { return sx(_j[2 * j]); }
    function jy(j as Number) as Float { return sy(_j[2 * j + 1]); }

    //! Draw the sampler's current pose centred at (cx, cy) in screen px.
    //! pxScale = screen px per 390-px design unit.
    function draw(dc as Graphics.Dc, sampler as PoseSampler, cx as Number, cy as Number, pxScale,
            mirror as Boolean, showGuides as Boolean) as Void {
        var def = sampler.def;
        var cam = def[:cam];
        _camX = cam[0];
        _camY = cam[1];
        _scale = cam[2] * pxScale;
        _px = pxScale;
        _cx = cx;
        _cy = cy;
        _mirror = mirror;
        _highlight = def[:highlight];
        _parts = (def[:parts] != null) ? def[:parts] : ALL_PARTS;
        _handBend = (def[:handBend] != null) ? def[:handBend] : 0.0;
        var p = sampler.pose;
        _natural = !_xray && _style != SKELETAL;
        _m = _mirror ? -1.0 : 1.0;
        _muscle = (def[:muscle] != null) ? def[:muscle] : 0;
        _legs = (def[:legs] != null) && def[:legs];
        _floorY = 0.0;
        _lk = 0.0;
        _roll = 0.0;
        if (def[:view] != null && def[:view] == VIEW_BUST) {
            _roll = p[12];
            if (_roll > 0.01 || _roll < -0.01) {
                var pv = (def[:pivot] != null) ? def[:pivot] : [0.0, FL_FLOOR];
                _pvX = pv[0];
                _pvY = pv[1];
                _rc = Math.cos(_roll * Skeleton.DEG);
                _rs = Math.sin(_roll * Skeleton.DEG);
            } else {
                _roll = 0.0;
            }
            var aaB = (dc has :setAntiAlias);
            if (aaB) {
                dc.setAntiAlias(true);
            }
            if (_legs) {
                _floorY = FL_FLOOR;
                drawProps(dc, def);
            }
            if (_natural) {
                if (_legs) {
                    nFrontLegs(dc, p);
                }
                drawBustNatural(dc, p);
                if (showGuides) {
                    drawArrows(dc, def, sampler);
                }
                if (aaB) {
                    dc.setAntiAlias(false);
                }
                return;
            }
            _far = false;
            for (var phase = 0; phase < 2; phase++) {
                _bustPhase = phase;
                for (var pass = (_xray ? PASS_RIM : PASS_CLASSIC); pass <= (_xray ? PASS_FILL : PASS_CLASSIC); pass++) {
                    _pass = pass;
                    drawBust(dc, p);
                }
            }
            _pass = PASS_CLASSIC;
            if (showGuides) {
                drawArrows(dc, def, sampler);
            }
            if (aaB) {
                dc.setAntiAlias(false);
            }
            return;
        }
        Skeleton.fk(p, _j);

        var aa = (dc has :setAntiAlias);
        if (aa) {
            dc.setAntiAlias(true);
        }
        var clip = def[:clip];
        if (clip != null) {
            dc.setClip(cx + (clip[0] * pxScale).toNumber(), cy + (clip[1] * pxScale).toNumber(),
                (clip[2] * pxScale).toNumber(), (clip[3] * pxScale).toNumber());
        }
        drawProps(dc, def);

        var equip = def[:equip];
        if (_natural) {
            if (equip != null) {
                drawEquip(dc, equip, p, true);
            }
            drawNatural(dc, def, p);
            if (equip != null) {
                drawEquip(dc, equip, p, false);
            }
        } else {
            var xr = _xray && _style != SKELETAL;
            var p0 = xr ? PASS_RIM : PASS_CLASSIC;
            var p1 = xr ? PASS_FILL : PASS_CLASSIC;
            // far side (X-ray: dimmer rim and body)
            _far = true;
            for (var pass = p0; pass <= p1; pass++) {
                _pass = pass;
                arm(dc, Skeleton.J_ELBOW_F, Skeleton.J_WRIST_F, p[Skeleton.P_FAF], Skeleton.PART_ARM_F, C_FAR);
                leg(dc, Skeleton.J_KNEE_F, Skeleton.J_ANKLE_F, p[Skeleton.P_FTF],
                    Skeleton.PART_THIGH_F, Skeleton.PART_SHIN_F, Skeleton.PART_FOOT_F, C_FAR);
            }
            // body: torso, head and near leg read as one rim-lit silhouette
            _far = false;
            for (var pass = p0; pass <= p1; pass++) {
                _pass = pass;
                if ((_parts & Skeleton.PART_TORSO) != 0) {
                    torso(dc, color(Skeleton.PART_TORSO, C_NEAR));
                }
                if ((_parts & Skeleton.PART_HEAD) != 0) {
                    head(dc, p[Skeleton.P_HEAD], color(Skeleton.PART_HEAD, C_NEAR));
                }
                leg(dc, Skeleton.J_KNEE_N, Skeleton.J_ANKLE_N, p[Skeleton.P_FTN],
                    Skeleton.PART_THIGH_N, Skeleton.PART_SHIN_N, Skeleton.PART_FOOT_N, C_NEAR);
            }
            // near arm on top with its own rim
            for (var pass = p0; pass <= p1; pass++) {
                _pass = pass;
                arm(dc, Skeleton.J_ELBOW_N, Skeleton.J_WRIST_N, p[Skeleton.P_FAN], Skeleton.PART_ARM_N, C_NEAR);
            }
            _pass = PASS_CLASSIC;
            if (equip != null) {
                drawEquip(dc, equip, p, true);
                drawEquip(dc, equip, p, false);
            }
        }

        if (showGuides) {
            drawRange(dc, def);
            drawArrows(dc, def, sampler);
        }
        if (clip != null) {
            dc.clearClip();
        }
        if (aa) {
            dc.setAntiAlias(false);
        }
    }

    // ---- Natural style ------------------------------------------------------
    // Default figure: clothed, skin-toned, three-tone shading from one light
    // (screen upper left), hair, shoes (bare feet in lower-leg close-ups), a
    // contact shadow, and each exercise's target muscles (:muscle bit flags)
    // drawn as their own shapes. The "X-ray figure" setting switches to the
    // anatomy X-ray style; low detail (SKELETAL) keeps the skeletal look.
    // Mirrors natural_figure() / natural_bust() in tools/motion/motion_model.py.
    // Uses only preallocated point buffers.
    // materials: [shadow, base, light]; *_F = far side
    static const N_SKIN = [0x8A5A3C, 0xC2875F, 0xE2AC84];
    static const N_SKIN_F = [0x4E3324, 0x71503A, 0x86624A];
    static const N_SHIRT = [0x1C4A5E, 0x2E7391, 0x4F9AB8];
    static const N_SHIRT_F = [0x11303D, 0x1D4A5E, 0x28607A];
    static const N_SHORTS = [0x1E2228, 0x2E333B, 0x474F5A];
    static const N_SHORTS_F = [0x121519, 0x1C2025, 0x272C33];
    static const N_SHOE = [0x8D959C, 0xC9CFD4, 0xEEF1F3];
    static const N_SHOE_F = [0x545A60, 0x767D83, 0x8E959B];
    static const N_MUSCLE = [0x8E2C28, 0xC8463E, 0xEE7A6C];
    static const N_MUSCLE_F = [0x5C1F1C, 0x8A3530, 0xA8473F];
    static const N_SOLE = 0x3B4046;
    static const N_HAIR = 0x2A1D16;
    static const N_HAIR_HI = 0x4A3326;
    static const N_EYE = 0x1A120D;
    static const N_GROUND = 0x171B1F;
    static const N_FIBRE = 0xF6B2A8;
    static const N_LX = -0.55;           // light direction, screen space
    static const N_LY = -0.83;
    static const N_INNER = 0.2;          // shade split, fraction of the dark half-width
    static const N_BAND0 = 0.32;         // highlight band, fractions of the lit half-width
    static const N_BAND1 = 0.78;
    static const N_SLEEVE = 0.55;        // cloth coverage along the upper arm / thigh
    static const N_SHORTS_LEN = 0.62;
    static const N_DETAIL_SCALE = 1.2;   // px per figure unit from which ear and eye are drawn
    // muscle belly profiles (5 samples between t0 and t1)
    static const N_TAPER = [0.55, 0.95, 1.0, 0.8, 0.35];
    static const N_SYM = [0.45, 0.9, 1.0, 0.9, 0.45];
    static const N_ROOT = [1.0, 0.95, 0.8, 0.5, 0.2];
    static const N_CHEST_B = [0.35, 0.7, 0.95, 1.0, 0.6];
    // target muscles (:muscle in ExercisePoseData); _N / _F = near / far
    static const M_CALF_N = 1;
    static const M_CALF_F = 2;
    static const M_TIB_N = 4;
    static const M_QUAD_N = 8;
    static const M_QUAD_F = 16;
    static const M_HAM_N = 32;
    static const M_HAM_F = 64;
    static const M_GLUTE_N = 128;
    static const M_GLUTE_F = 256;
    static const M_HIPF_N = 512;
    static const M_HIPF_F = 1024;
    static const M_BACK = 2048;
    static const M_CHEST = 4096;
    static const M_SHLD_N = 8192;
    static const M_FOOT_N = 16384;
    static const M_ADD_N = 32768;
    static const M_ADD_F = 65536;
    static const M_NECK = 131072;
    static const M_ABS = 262144;          // abdominals / obliques
    static const M_FARM_N = 524288;       // near forearm (wrist flexors)

    //! Half-width of a profile at t (linear between PROFILE_T samples).
    hidden function nWidth(prof as Array, t) as Float {
        var ts = FigureShapes.PROFILE_T;
        var n = ts.size();
        for (var i = 1; i < n; i++) {
            if (t <= ts[i] || i == n - 1) {
                var t0 = ts[i - 1];
                var t1 = ts[i];
                var f = (t1 == t0) ? 0.0 : (t - t0) / (t1 - t0);
                if (f < 0.0) {
                    f = 0.0;
                } else if (f > 1.0) {
                    f = 1.0;
                }
                return (prof[i - 1] + (prof[i] - prof[i - 1]) * f).toFloat();
            }
        }
        return prof[n - 1].toFloat();
    }

    //! True when the segment's left normal (figure space) faces the light.
    hidden function nLitLeft(nx, ny) as Boolean {
        return _m * nx * N_LX - ny * N_LY > 0;
    }

    hidden function nRad(v) as Number {
        var r = (v * _scale).toNumber();
        return (r < 1) ? 1 : r;
    }

    hidden function nLines(dc as Graphics.Dc, pts as Array, i0 as Number, i1 as Number, c as Number, pen as Number) as Void {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen);
        for (var i = i0; i < i1; i++) {
            dc.drawLine(pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1]);
        }
        dc.setPenWidth(1);
    }

    //! Rounded joint in two tones: shadow circle, base circle shifted to the light.
    hidden function nCap(dc as Graphics.Dc, x, y, lx, ly, wl, wd, mat as Array) as Void {
        var r = (wl + wd) / 2;
        var off = (wl - wd) / 2;
        dc.setColor(mat[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(sx(x + lx * off).toNumber(), sy(y + ly * off).toNumber(), nRad(r));
        var o2 = off + r * 0.3;
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(sx(x + lx * o2).toNumber(), sy(y + ly * o2).toNumber(), nRad(r * 0.7));
    }

    //! Shaded segment (or its t0..t1 part, widths scaled by k): shadow body,
    //! base tone on the lit side past the axis, then a highlight band.
    hidden function nSeg(dc as Graphics.Dc, ax, ay, bx, by, left as Array, right as Array, mat as Array,
            t0, t1, k, caps as Boolean) as Void {
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln < 0.001) {
            return;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        var ll = nLitLeft(nx, ny);
        var sg = ll ? 1.0 : -1.0;
        var litW = ll ? left : right;
        var darkW = ll ? right : left;
        var lx = sg * nx;                       // unit normal toward the light
        var ly = sg * ny;
        if (caps) {
            nCap(dc, ax + dx * t0, ay + dy * t0, lx, ly, nWidth(litW, t0) * k, nWidth(darkW, t0) * k, mat);
            nCap(dc, ax + dx * t1, ay + dy * t1, lx, ly, nWidth(litW, t1) * k, nWidth(darkW, t1) * k, mat);
        }
        var ts = FigureShapes.PROFILE_T;
        var n = ts.size();
        for (var i = 0; i < n; i++) {
            var tt = t0 + (t1 - t0) * ts[i];
            var cx0 = ax + dx * tt;
            var cy0 = ay + dy * tt;
            var wl = nWidth(litW, tt) * k;
            var wd = nWidth(darkW, tt) * k;
            var r = 2 * n - 1 - i;
            setPt(_nA[i], sx(cx0 + lx * wl), sy(cy0 + ly * wl));
            setPt(_nA[r], sx(cx0 - lx * wd), sy(cy0 - ly * wd));
            setPt(_nB[i], sx(cx0 + lx * wl), sy(cy0 + ly * wl));
            setPt(_nB[r], sx(cx0 - lx * wd * N_INNER), sy(cy0 - ly * wd * N_INNER));
            setPt(_nC[i], sx(cx0 + lx * wl * N_BAND1), sy(cy0 + ly * wl * N_BAND1));
            setPt(_nC[r], sx(cx0 + lx * wl * N_BAND0), sy(cy0 + ly * wl * N_BAND0));
        }
        dc.setColor(mat[0], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nA);
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nB);
        dc.setColor(mat[2], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nC);
    }

    //! Muscle belly along a segment from t0 to t1: side 1 = left normal,
    //! -1 = right normal, 0 = centred across the axis. Base tone plus a
    //! highlight line.
    hidden function nBelly(dc as Graphics.Dc, ax, ay, bx, by, left as Array, right as Array, side as Number,
            t0, t1, bulge as Array, mat as Array) as Void {
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln < 0.001) {
            ln = 1.0;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        for (var i = 0; i < 5; i++) {
            var t = t0 + (t1 - t0) * i / 4.0;
            var b = bulge[i];
            var cx0 = ax + dx * t;
            var cy0 = ay + dy * t;
            var wo;
            var wi;
            var wh;
            if (side == 0) {
                wo = nWidth(left, t) * 0.55 * b;
                wi = -nWidth(right, t) * 0.55 * b;
                wh = nWidth(left, t) * 0.3 * b;
            } else {
                var w = nWidth((side > 0) ? left : right, t);
                wo = side * w * 0.96;
                wi = side * w * (1.0 - 0.85 * b);
                wh = side * w * (0.9 - 0.3 * b);
            }
            setPt(_nA[i], sx(cx0 + nx * wo), sy(cy0 + ny * wo));
            setPt(_nA[9 - i], sx(cx0 + nx * wi), sy(cy0 + ny * wi));
            setPt(_nB[i], sx(cx0 + nx * wh), sy(cy0 + ny * wh));
        }
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nA);
        nLines(dc, _nB, 1, 3, mat[2], 1);
    }

    //! Foot: outline in the base tone, a sole line and a light instep. Shoes,
    //! or bare skin in close-ups; arch muscles when they are the target.
    hidden function nFoot(dc as Graphics.Dc, an as Number, angle, mat as Array, sole as Number, arch as Array?) as Void {
        var ax = _j[2 * an];
        var ay = _j[2 * an + 1];
        var fx = Math.cos(angle * Skeleton.DEG);
        var fy = Math.sin(angle * Skeleton.DEG);
        var outline = FigureShapes.FOOT_OUTLINE;
        for (var i = 0; i < outline.size(); i++) {
            var lx = outline[i][0];
            var ly = outline[i][1];
            setPt(_foot[i], sx(ax + lx * fx - ly * fy), sy(ay + lx * fy + ly * fx));
        }
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_foot);
        nLines(dc, _foot, 1, 7, sole, 2);       // heel -> toe tip along the bottom
        nLines(dc, _foot, 8, 10, mat[2], 1);    // instep
        if (arch != null) {
            // sole between heel and ball, pulled toward the instep
            var cx0 = (_foot[3][0] + _foot[9][0]) / 2.0;
            var cy0 = (_foot[3][1] + _foot[9][1]) / 2.0;
            for (var i = 0; i < 5; i++) {
                var q = _foot[2 + i];
                setPt(_nA[i], q[0], q[1]);
                setPt(_nA[9 - i], q[0] + (cx0 - q[0]) * 0.45, q[1] + (cy0 - q[1]) * 0.45);
                setPt(_nB[i], q[0] + (cx0 - q[0]) * 0.45, q[1] + (cy0 - q[1]) * 0.45);
            }
            dc.setColor(arch[1], Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(_nA);
            nLines(dc, _nB, 1, 3, arch[2], 1);
        }
    }

    hidden function nLeg(dc as Graphics.Dc, kn as Number, an as Number, heel as Number, footAngle,
            pThigh as Number, pShin as Number, pFoot as Number, near as Boolean) as Void {
        var skin = near ? N_SKIN : N_SKIN_F;
        var mus = near ? N_MUSCLE : N_MUSCLE_F;
        var m = _muscle;
        var kx = _j[2 * kn];
        var ky = _j[2 * kn + 1];
        if ((_parts & pShin) != 0) {
            var ax = _j[2 * an];
            var ay = _j[2 * an + 1];
            var sl = FigureShapes.SHIN_L;
            var sr = FigureShapes.SHIN_R;
            nSeg(dc, kx, ky, ax, ay, sl, sr, skin, 0.0, 1.0, 1.0, true);
            if (near && (m & M_TIB_N) != 0) {
                nBelly(dc, kx, ky, ax, ay, sl, sr, 1, 0.08, 0.7, N_SYM, mus);
            }
            if ((m & (near ? M_CALF_N : M_CALF_F)) != 0) {
                nBelly(dc, kx, ky, ax, ay, sl, sr, -1, 0.06, 0.66, N_TAPER, mus);
                // Achilles tendon: calf belly to the heel
                var dx = ax - kx;
                var dy = ay - ky;
                var ln = Math.sqrt(dx * dx + dy * dy);
                if (ln < 0.001) {
                    ln = 1.0;
                }
                var nx = -dy / ln;
                var ny = dx / ln;
                var wt = nWidth(sr, 0.66) * 0.75;
                dc.setColor(near ? N_FIBRE : mus[2], Graphics.COLOR_TRANSPARENT);
                dc.drawLine(sx(kx + dx * 0.66 - nx * wt).toNumber(), sy(ky + dy * 0.66 - ny * wt).toNumber(),
                    sx(_j[2 * heel] + 0.4 * dx / ln).toNumber(), sy(_j[2 * heel + 1] + 0.4 * dy / ln).toNumber());
            }
        }
        if ((_parts & pThigh) != 0) {
            var hx = _j[0];
            var hy = _j[1];
            var tl = FigureShapes.THIGH_L;
            var tr = FigureShapes.THIGH_R;
            nSeg(dc, hx, hy, kx, ky, tl, tr, skin, N_SHORTS_LEN, 1.0, 1.0, true);
            nSeg(dc, hx, hy, kx, ky, tl, tr, near ? N_SHORTS : N_SHORTS_F, 0.0, N_SHORTS_LEN, 1.06, false);
            if ((m & (near ? M_QUAD_N : M_QUAD_F)) != 0) {
                nBelly(dc, hx, hy, kx, ky, tl, tr, 1, 0.08, 0.9, N_SYM, mus);
            }
            if ((m & (near ? M_HAM_N : M_HAM_F)) != 0) {
                nBelly(dc, hx, hy, kx, ky, tl, tr, -1, 0.1, 0.88, N_SYM, mus);
            }
            if ((m & (near ? M_ADD_N : M_ADD_F)) != 0) {
                nBelly(dc, hx, hy, kx, ky, tl, tr, 0, 0.1, 0.85, N_SYM, mus);
            }
            if ((m & (near ? M_GLUTE_N : M_GLUTE_F)) != 0) {
                nBelly(dc, hx, hy, kx, ky, tl, tr, -1, 0.0, 0.4, N_ROOT, mus);
            }
            if ((m & (near ? M_HIPF_N : M_HIPF_F)) != 0) {
                nBelly(dc, hx, hy, kx, ky, tl, tr, 1, 0.0, 0.45, N_ROOT, mus);
            }
        }
        if ((_parts & pFoot) != 0) {
            var arch = (near && (m & M_FOOT_N) != 0) ? mus : null;
            if (_bare) {
                nFoot(dc, an, footAngle, skin, skin[0], arch);
            } else {
                nFoot(dc, an, footAngle, near ? N_SHOE : N_SHOE_F, N_SOLE, arch);
            }
        }
    }

    hidden function nArm(dc as Graphics.Dc, el as Number, wr as Number, forearmAngle, part as Number,
            near as Boolean) as Void {
        if ((_parts & part) == 0) {
            return;
        }
        var skin = near ? N_SKIN : N_SKIN_F;
        var ha = (forearmAngle + _handBend) * Skeleton.DEG;
        var wx = _j[2 * wr];
        var wy = _j[2 * wr + 1];
        nSeg(dc, wx, wy, wx + FigureShapes.HAND_LEN * Math.cos(ha), wy + FigureShapes.HAND_LEN * Math.sin(ha),
            FigureShapes.HAND_L, FigureShapes.HAND_R, skin, 0.0, 1.0, 1.0, false);
        nSeg(dc, _j[2 * el], _j[2 * el + 1], wx, wy, FigureShapes.FARM_L, FigureShapes.FARM_R, skin, 0.0, 1.0, 1.0, true);
        var sh = Skeleton.J_SHOULDER;
        var sx0 = _j[2 * sh];
        var sy0 = _j[2 * sh + 1];
        nSeg(dc, sx0, sy0, _j[2 * el], _j[2 * el + 1], FigureShapes.UARM_L, FigureShapes.UARM_R,
            skin, 0.0, 1.0, 1.0, true);
        nSeg(dc, sx0, sy0, _j[2 * el], _j[2 * el + 1], FigureShapes.UARM_L, FigureShapes.UARM_R,
            near ? N_SHIRT : N_SHIRT_F, 0.0, N_SLEEVE, 1.12, false);
        if (near && (_muscle & M_SHLD_N) != 0) {
            nBelly(dc, sx0, sy0, _j[2 * el], _j[2 * el + 1], FigureShapes.UARM_L, FigureShapes.UARM_R,
                0, 0.0, 0.45, N_ROOT, N_MUSCLE);
        }
        if (near && (_muscle & M_FARM_N) != 0) {
            nBelly(dc, _j[2 * el], _j[2 * el + 1], wx, wy, FigureShapes.FARM_L, FigureShapes.FARM_R,
                0, 0.05, 0.6, N_ROOT, N_MUSCLE);
        }
    }

    //! Shirt along the spine curve in three tones, shorts over the pelvis,
    //! back or chest muscles along the curve when they are the target.
    hidden function nTorso(dc as Graphics.Dc) as Void {
        var hx = _j[2 * Skeleton.J_HIP];
        var hy = _j[2 * Skeleton.J_HIP + 1];
        var shx = _j[2 * Skeleton.J_SHOULDER];
        var shy = _j[2 * Skeleton.J_SHOULDER + 1];
        var qx = 2 * _j[2 * Skeleton.J_SPINE_C] - (hx + shx) / 2;
        var qy = 2 * _j[2 * Skeleton.J_SPINE_C + 1] - (hy + shy) / 2;
        var n = FigureShapes.TORSO_N;
        var back = FigureShapes.TORSO_BACK;
        var front = FigureShapes.TORSO_FRONT;
        var ll = true;
        for (var i = 0; i <= n; i++) {
            var t = i.toFloat() / n;
            var u = 1.0 - t;
            var fx = u * u * hx + 2 * u * t * qx + t * t * shx;
            var fy = u * u * hy + 2 * u * t * qy + t * t * shy;
            var tx = 2 * u * (qx - hx) + 2 * t * (shx - qx);
            var ty = 2 * u * (qy - hy) + 2 * t * (shy - qy);
            var ln = Math.sqrt(tx * tx + ty * ty);
            if (ln < 0.001) {
                ln = 1.0;
            }
            var nx = -ty / ln;                  // left normal = back
            var ny = tx / ln;
            _tf[4 * i] = fx;
            _tf[4 * i + 1] = fy;
            _tf[4 * i + 2] = nx;
            _tf[4 * i + 3] = ny;
            if (i == 0) {
                ll = nLitLeft(nx, ny);
            }
            var wb = back[i];
            var wf = front[i];
            var sg = ll ? 1.0 : -1.0;
            var lw = ll ? wb : wf;
            var dw = ll ? wf : wb;
            var r = 2 * (n + 1) - 1 - i;
            setPt(_torso[i], sx(fx + nx * wb), sy(fy + ny * wb));
            setPt(_torso[r], sx(fx - nx * wf), sy(fy - ny * wf));
            setPt(_tB[i], sx(fx + sg * nx * lw), sy(fy + sg * ny * lw));
            setPt(_tB[r], sx(fx - sg * nx * dw * N_INNER), sy(fy - sg * ny * dw * N_INNER));
            setPt(_tC[i], sx(fx + sg * nx * lw * N_BAND1), sy(fy + sg * ny * lw * N_BAND1));
            setPt(_tC[r], sx(fx + sg * nx * lw * N_BAND0), sy(fy + sg * ny * lw * N_BAND0));
            if (i <= 2) {
                setPt(_nWaist[i], sx(fx + nx * wb), sy(fy + ny * wb));
                setPt(_nWaist[5 - i], sx(fx - nx * wf), sy(fy - ny * wf));
            }
        }
        dc.setColor(N_SHORTS[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(sx(hx).toNumber(), sy(hy).toNumber(), nRad((back[0] + front[0]) / 2));
        dc.setColor(N_SHIRT[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(sx(shx).toNumber(), sy(shy).toNumber(), nRad((back[n] + front[n]) / 2));
        dc.fillPolygon(_torso);
        dc.setColor(N_SHIRT[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_tB);
        dc.setColor(N_SHIRT[2], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_tC);
        dc.setColor(N_SHORTS[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nWaist);
        dc.setColor(N_SHORTS[2], Graphics.COLOR_TRANSPARENT);
        dc.drawLine(_nWaist[2][0], _nWaist[2][1], _nWaist[3][0], _nWaist[3][1]);
        // back muscles along the back (samples 1..5), chest along the front (2..6),
        // abdominals along the front (1..5)
        for (var g = 0; g < 3; g++) {
            if ((_muscle & ((g == 0) ? M_BACK : ((g == 1) ? M_CHEST : M_ABS))) == 0) {
                continue;
            }
            var sgn = (g == 0) ? 1.0 : -1.0;
            var i0 = (g == 1) ? 2 : 1;
            var prof = (g == 0) ? back : front;
            var bulge = (g == 1) ? N_CHEST_B : N_SYM;
            for (var k = 0; k < 5; k++) {
                var s = i0 + k;
                var fx = _tf[4 * s];
                var fy = _tf[4 * s + 1];
                var w = sgn * prof[s];
                var nx = _tf[4 * s + 2] * w;
                var ny = _tf[4 * s + 3] * w;
                var b = bulge[k];
                setPt(_nA[k], sx(fx + nx * 0.92), sy(fy + ny * 0.92));
                setPt(_nA[9 - k], sx(fx + nx * (1.0 - 0.8 * b)), sy(fy + ny * (1.0 - 0.8 * b)));
                setPt(_nB[k], sx(fx + nx * (0.88 - 0.3 * b)), sy(fy + ny * (0.88 - 0.3 * b)));
            }
            dc.setColor(N_MUSCLE[1], Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(_nA);
            nLines(dc, _nB, 1, 3, N_MUSCLE[2], 1);
        }
    }

    //! Neck, shaded skull and jaw, hair from the brow over the crown to the
    //! nape; ear and eye once the figure is large enough.
    hidden function nHead(dc as Graphics.Dc, headAngle) as Void {
        var hdx = Math.cos(headAngle * Skeleton.DEG);
        var hdy = Math.sin(headAngle * Skeleton.DEG);
        var shx = _j[2 * Skeleton.J_SHOULDER];
        var shy = _j[2 * Skeleton.J_SHOULDER + 1];
        var reach = Skeleton.NECK + NECK_EXTRA;
        nSeg(dc, shx, shy, shx + reach * hdx, shy + reach * hdy, FigureShapes.NECK_L, FigureShapes.NECK_R, N_SKIN,
            0.0, 1.0, 1.0, false);
        var hx = _j[2 * Skeleton.J_HEAD];
        var hy = _j[2 * Skeleton.J_HEAD + 1];
        var fcx = hdy;                          // face = right normal of the neck
        var fcy = -hdx;
        var hsx = sx(hx);
        var hsy = sy(hy);
        var jsx = sx(hx + fcx * 2.2 - hdx * 2.6);
        var jsy = sy(hy + fcy * 2.2 - hdy * 2.6);
        var headR = FigureShapes.HEAD_DRAW_R;
        var jawR = FigureShapes.JAW_R;
        dc.setColor(N_SKIN[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(hsx.toNumber(), hsy.toNumber(), nRad(headR));
        dc.fillCircle(jsx.toNumber(), jsy.toNumber(), nRad(jawR));
        dc.setColor(N_SKIN[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((hsx + N_LX * 1.2 * _scale).toNumber(), (hsy + N_LY * 1.2 * _scale).toNumber(), nRad(headR * 0.8));
        dc.fillCircle((jsx + N_LX * 0.8 * _scale).toNumber(), (jsy + N_LY * 0.8 * _scale).toNumber(), nRad(jawR * 0.75));
        dc.setColor(N_SKIN[2], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((hsx + N_LX * 2.6 * _scale).toNumber(), (hsy + N_LY * 2.6 * _scale).toNumber(), nRad(headR * 0.35));
        // hair stays on the skull outline (no wider than the head)
        var fa = Math.atan2(fcy, fcx);
        var rr = headR;
        for (var i = 0; i < 9; i++) {
            var ang = fa + (55.0 + 22.5 * i) * Skeleton.DEG;
            setPt(_nHair[i], sx(hx + rr * Math.cos(ang)), sy(hy + rr * Math.sin(ang)));
        }
        setPt(_nHair[9], sx(hx - fcx * 1.2 + hdx * 1.6), sy(hy - fcy * 1.2 + hdy * 1.6));
        dc.setColor(N_HAIR, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nHair);
        nLines(dc, _nHair, 1, 4, N_HAIR_HI, 1);
        if (_scale >= N_DETAIL_SCALE) {
            dc.setColor(N_SKIN[0], Graphics.COLOR_TRANSPARENT);
            dc.fillEllipse(sx(hx - fcx * 0.6 - hdx * 0.4).toNumber(), sy(hy - fcy * 0.6 - hdy * 0.4).toNumber(),
                nRad(1.0), nRad(1.5));
            dc.setColor(N_EYE, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(sx(hx + fcx * 3.9 + hdx * 0.6).toNumber(), sy(hy + fcy * 3.9 + hdy * 0.6).toNumber(), nRad(0.7));
        }
    }

    //! Natural figure: contact shadows, far limbs, torso, head, near limbs.
    hidden function drawNatural(dc as Graphics.Dc, def, p as Array) as Void {
        _m = _mirror ? -1.0 : 1.0;
        _muscle = (def[:muscle] != null) ? def[:muscle] : 0;
        _bare = _parts != ALL_PARTS;            // lower-leg close-ups: bare feet, no shadow
        if ((def[:props] & 1) != 0 && !_bare) {
            dc.setColor(N_GROUND, Graphics.COLOR_TRANSPARENT);
            for (var s = 0; s < 2; s++) {
                var hn = (s == 0) ? Skeleton.J_HEEL_F : Skeleton.J_HEEL_N;
                var tn = (s == 0) ? Skeleton.J_TOE_F : Skeleton.J_TOE_N;
                var lo = (_j[2 * hn + 1] < _j[2 * tn + 1]) ? _j[2 * hn + 1] : _j[2 * tn + 1];
                if (lo < 1.5) {
                    var x0 = sx(_j[2 * hn]);
                    var x1 = sx(_j[2 * tn]);
                    var rx = ((x1 > x0) ? x1 - x0 : x0 - x1) / 2 + 2.0 * _scale;
                    dc.fillEllipse(((x0 + x1) / 2).toNumber(), (sy(0) + 0.6 * _scale).toNumber(), rx.toNumber(), nRad(1.4));
                }
            }
        }
        nArm(dc, Skeleton.J_ELBOW_F, Skeleton.J_WRIST_F, p[Skeleton.P_FAF], Skeleton.PART_ARM_F, false);
        nLeg(dc, Skeleton.J_KNEE_F, Skeleton.J_ANKLE_F, Skeleton.J_HEEL_F, p[Skeleton.P_FTF],
            Skeleton.PART_THIGH_F, Skeleton.PART_SHIN_F, Skeleton.PART_FOOT_F, false);
        if ((_parts & Skeleton.PART_TORSO) != 0) {
            nTorso(dc);
        }
        if ((_parts & Skeleton.PART_HEAD) != 0) {
            nHead(dc, p[Skeleton.P_HEAD]);
        }
        nLeg(dc, Skeleton.J_KNEE_N, Skeleton.J_ANKLE_N, Skeleton.J_HEEL_N, p[Skeleton.P_FTN],
            Skeleton.PART_THIGH_N, Skeleton.PART_SHIN_N, Skeleton.PART_FOOT_N, true);
        nArm(dc, Skeleton.J_ELBOW_N, Skeleton.J_WRIST_N, p[Skeleton.P_FAN], Skeleton.PART_ARM_N, true);
    }

    // ---- Front view (bust) --------------------------------------------------
    // Pose reuse: p[0] head tilt (deg), p[1] / p[2] left / right shoulder lift.
    // Mirrors bust_shapes() in tools/motion/motion_model.py.
    static const VIEW_BUST = 1;

    // Front figure, hip up, built like the side figure (tapered segments with
    // rounded joints). Mirrors front_shapes() in tools/motion/motion_model.py.
    static const F_NEAR_K = 0.95;
    static const F_FAR_K = 0.62;
    static const F_TORSO_Y = [0.0, 5.0, 10.0, 15.0, 20.0, 25.0, 29.0];
    static const F_TORSO_W = [7.4, 6.9, 6.5, 6.8, 7.9, 8.9, 9.0];
    static const F_TORSO_LIFT = [0.0, 0.0, 0.0, 0.0, 0.2, 0.6, 1.0];

    //! 3/4 projection (figure's right side foreshortened) to screen px.
    hidden function fp(x, y) as Array {
        var k = (_lk > 0) ? _lk : ((x > 0) ? F_FAR_K : F_NEAR_K);
        var px = x * k;
        if (_roll != 0.0) {
            var dx = px - _pvX;
            var dy = y - _pvY;
            px = _pvX + dx * _rc - dy * _rs;
            y = _pvY + dx * _rs + dy * _rc;
        }
        return [sx(px).toNumber(), sy(y).toNumber()];
    }

    hidden function fCircle(dc as Graphics.Dc, x, y, r) as Void {
        var pt = fp(x, y);
        var rr = (_lk > 0) ? r * _lr : ((x > 0) ? r * (F_FAR_K + 0.2) : r);
        circ(dc, pt[0], pt[1], (rr * _scale).toNumber());
    }

    hidden function fCapsule(dc as Graphics.Dc, ax, ay, bx, by, w0, w1) as Void {
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln <= 0) {
            ln = 1.0;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        poly(dc, [fp(ax + nx * w0, ay + ny * w0), fp(bx + nx * w1, by + ny * w1),
            fp(bx - nx * w1, by - ny * w1), fp(ax - nx * w0, ay - ny * w0)]);
        fCircle(dc, ax, ay, w0);
        fCircle(dc, bx, by, w1);
    }

    static const F_UARM = 15.1;
    static const F_FARM = 14.0;
    static const F_HAND = 4.5;
    static const F_GAP = 0.7;

    //! Arm from the shoulder by angles (deg). outline: thin black gap first,
    //! so an arm in front of the torso stays readable.
    hidden function fArm(dc as Graphics.Dc, side, lift, ua, fa, col as Number, outline as Boolean) as Void {
        var shx = side * 11.4;
        var shy = 27.5 + lift;
        var ur = Math.toRadians(ua);
        var fr = Math.toRadians(fa);
        var ex = shx + F_UARM * Math.cos(ur);
        var ey = shy + F_UARM * Math.sin(ur);
        var wx = ex + F_FARM * Math.cos(fr);
        var wy = ey + F_FARM * Math.sin(fr);
        var hx = wx + F_HAND * Math.cos(fr);
        var hy = wy + F_HAND * Math.sin(fr);
        if (outline) {
            ink(dc, Theme.BG);
            fCapsule(dc, wx, wy, hx, hy, 1.5 + F_GAP, 0.8 + F_GAP);
            fCapsule(dc, ex, ey, wx, wy, 2.0 + F_GAP, 1.4 + F_GAP);
            fCapsule(dc, shx, shy, ex, ey, 2.6 + F_GAP, 1.9 + F_GAP);
        }
        ink(dc, col);
        fCapsule(dc, wx, wy, hx, hy, 1.5, 0.8);
        fCapsule(dc, ex, ey, wx, wy, 2.0, 1.4);
        fCapsule(dc, shx, shy, ex, ey, 2.6, 1.9);
        fCircle(dc, side * 10.6, 27.4 + lift, 3.4);
    }

    hidden function fRot(x, y, tilt, py) as Array {
        var r = Math.toRadians(tilt);
        var c = Math.cos(r);
        var sn = Math.sin(r);
        return [x * c - (y - py) * sn, py + x * sn + (y - py) * c];
    }

    hidden function drawBust(dc as Graphics.Dc, p as Array) as Void {
        var tilt = p[0];
        var ll = p[1];
        var lr = p[2];
        var shrug = 0.8 * ((ll > lr) ? ll : lr);
        var neckOn = (_highlight & 2) != 0;
        var rFront = p[7] > 0.5;
        var body = (_bustPhase == 0);
        if (body && _legs) {
            frontLegs(dc, p);
        }
        if (body && !rFront) {
            fArm(dc, 1, lr, p[5], p[6], C_NEAR, false);   // far arm behind the torso, same tone
        }
        // torso: left edge up, trapezius to the neck, then the right side down
        var n = F_TORSO_Y.size();
        var pts = new [2 * (n + 3)];
        var k = 0;
        for (var i = 0; i < n; i++) {
            pts[k] = fp(-F_TORSO_W[i], F_TORSO_Y[i] + F_TORSO_LIFT[i] * ll);
            k++;
        }
        pts[k] = fp(-9.0, 31.4 + ll);
        pts[k + 1] = fp(-5.6, 32.6 + 0.6 * shrug);
        pts[k + 2] = fp(-2.5, 33.4 + shrug);
        pts[k + 3] = fp(2.5, 33.4 + shrug);
        pts[k + 4] = fp(5.6, 32.6 + 0.6 * shrug);
        pts[k + 5] = fp(9.0, 31.4 + lr);
        k += 6;
        for (var i = n - 1; i >= 0; i--) {
            pts[k] = fp(F_TORSO_W[i], F_TORSO_Y[i] + F_TORSO_LIFT[i] * lr);
            k++;
        }
        if (body) {
        ink(dc, color(1, C_NEAR));
        poly(dc, pts);
        }
        if (body && neckOn) {
            ink(dc, Theme.GREEN);
            for (var sd = -1; sd <= 1; sd += 2) {
                var lift = (sd < 0) ? ll : lr;
                poly(dc, [fp(sd * 2.5, 33.4 + shrug), fp(sd * 5.6, 32.6 + 0.6 * shrug), fp(sd * 9.0, 31.4 + lift),
                    fp(sd * 9.4, 29.0 + lift), fp(sd * 5.0, 30.0 + 0.6 * shrug), fp(sd * 2.2, 30.6 + shrug)]);
            }
        }
        if (!body) {
            fArm(dc, -1, ll, p[3], p[4], color(1, C_NEAR), true);
            if (rFront) {
                fArm(dc, 1, lr, p[5], p[6], C_NEAR, true);    // e.g. holding the other arm
            }
            return;
        }
        // neck, jaw, skull, nose rotate with the head tilt around the neck base
        var py = 31.0 + shrug;
        var n1 = fRot(0.0, py + 6.0, tilt, py);
        ink(dc, neckOn ? Theme.GREEN : C_NEAR);
        var dx = n1[0];
        var dy = n1[1] - py;
        var ln = Math.sqrt(dx * dx + dy * dy);
        var nx = -dy / ln;
        var ny = dx / ln;
        poly(dc, [fp(nx * 2.4, py + ny * 2.4), fp(n1[0] + nx * 2.1, n1[1] + ny * 2.1),
            fp(n1[0] - nx * 2.1, n1[1] - ny * 2.1), fp(-nx * 2.4, py - ny * 2.4)]);
        ink(dc, C_NEAR);
        var jaw = fRot(-1.0, py + 8.2, tilt, py);
        var skull = fRot(0.0, py + 11.5, tilt, py);
        var nose = fRot(-5.4, py + 10.6, tilt, py);
        fHead(dc, jaw, 3.9);
        fHead(dc, skull, 6.0);
        fHead(dc, nose, 1.2);
    }

    //! Head parts keep their radius (not foreshortened), as in the preview.
    hidden function fHead(dc as Graphics.Dc, c as Array, r) as Void {
        var pt = fp(c[0], c[1]);
        circ(dc, pt[0], pt[1], (r * _scale).toNumber());
    }

    // ---- Natural bust (front 3/4 view) -----------------------------------
    // Mirrors natural_bust() in tools/motion/motion_model.py.

    //! fp() into a preallocated point.
    hidden function fSet(pt as Array, x, y) as Void {
        var k = (_lk > 0) ? _lk : ((x > 0) ? F_FAR_K : F_NEAR_K);
        var px = x * k;
        if (_roll != 0.0) {
            var dx = px - _pvX;
            var dy = y - _pvY;
            px = _pvX + dx * _rc - dy * _rs;
            y = _pvY + dx * _rs + dy * _rc;
        }
        pt[0] = sx(px).toNumber();
        pt[1] = sy(y).toNumber();
    }

    //! Radius in px; the far side (x > 0) is foreshortened.
    hidden function fRad(x, r) as Number {
        var v = ((_lk > 0) ? r * _lr : ((x > 0) ? r * (F_FAR_K + 0.2) : r)) * _scale;
        return (v < 1) ? 1 : v.toNumber();
    }

    hidden function fDot(dc as Graphics.Dc, x, y, rx, r, c as Number) as Void {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        fSet(_q4a[0], x, y);
        dc.fillCircle(_q4a[0][0], _q4a[0][1], fRad(rx, r));
    }

    //! Shaded capsule: shadow body and caps, base tone toward the light, band.
    hidden function fShade(dc as Graphics.Dc, ax, ay, bx, by, w0, w1, mat as Array) as Void {
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln <= 0) {
            ln = 1.0;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        var sg = nLitLeft(nx, ny) ? 1.0 : -1.0;
        var lx = sg * nx;
        var ly = sg * ny;
        fDot(dc, ax, ay, ax, w0, mat[0]);
        fDot(dc, ax + lx * w0 * 0.3, ay + ly * w0 * 0.3, ax, w0 * 0.7, mat[1]);
        fDot(dc, bx, by, bx, w1, mat[0]);
        fDot(dc, bx + lx * w1 * 0.3, by + ly * w1 * 0.3, bx, w1 * 0.7, mat[1]);
        fSet(_q4a[0], ax + lx * w0, ay + ly * w0);
        fSet(_q4a[1], bx + lx * w1, by + ly * w1);
        fSet(_q4a[2], bx - lx * w1, by - ly * w1);
        fSet(_q4a[3], ax - lx * w0, ay - ly * w0);
        fSet(_q4b[0], ax + lx * w0, ay + ly * w0);
        fSet(_q4b[1], bx + lx * w1, by + ly * w1);
        fSet(_q4b[2], bx - lx * w1 * N_INNER, by - ly * w1 * N_INNER);
        fSet(_q4b[3], ax - lx * w0 * N_INNER, ay - ly * w0 * N_INNER);
        fSet(_q4c[0], ax + lx * w0 * N_BAND1, ay + ly * w0 * N_BAND1);
        fSet(_q4c[1], bx + lx * w1 * N_BAND1, by + ly * w1 * N_BAND1);
        fSet(_q4c[2], bx + lx * w1 * N_BAND0, by + ly * w1 * N_BAND0);
        fSet(_q4c[3], ax + lx * w0 * N_BAND0, ay + ly * w0 * N_BAND0);
        dc.setColor(mat[0], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4a);
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4b);
        dc.setColor(mat[2], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4c);
    }

    //! Black gap capsule so an arm in front of the torso stays readable.
    hidden function fGap(dc as Graphics.Dc, ax, ay, bx, by, w0, w1) as Void {
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln <= 0) {
            ln = 1.0;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        fSet(_q4a[0], ax + nx * w0, ay + ny * w0);
        fSet(_q4a[1], bx + nx * w1, by + ny * w1);
        fSet(_q4a[2], bx - nx * w1, by - ny * w1);
        fSet(_q4a[3], ax - nx * w0, ay - ny * w0);
        dc.setColor(Theme.BG, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4a);
        fDot(dc, ax, ay, ax, w0, Theme.BG);
        fDot(dc, bx, by, bx, w1, Theme.BG);
    }

    hidden function nBustArm(dc as Graphics.Dc, side, lift, ua, fa, outline as Boolean) as Void {
        var far = side > 0;
        var skin = far ? N_SKIN_F : N_SKIN;
        var shirt = far ? N_SHIRT_F : N_SHIRT;
        var shx = side * 11.4;
        var shy = 27.5 + lift;
        var ur = Math.toRadians(ua);
        var fr = Math.toRadians(fa);
        var ex = shx + F_UARM * Math.cos(ur);
        var ey = shy + F_UARM * Math.sin(ur);
        var wx = ex + F_FARM * Math.cos(fr);
        var wy = ey + F_FARM * Math.sin(fr);
        var hx = wx + F_HAND * Math.cos(fr);
        var hy = wy + F_HAND * Math.sin(fr);
        if (outline) {
            fGap(dc, wx, wy, hx, hy, 1.5 + F_GAP, 0.8 + F_GAP);
            fGap(dc, ex, ey, wx, wy, 2.0 + F_GAP, 1.4 + F_GAP);
            fGap(dc, shx, shy, ex, ey, 2.9 + F_GAP, 1.9 + F_GAP);
        }
        fShade(dc, wx, wy, hx, hy, 1.5, 0.8, skin);
        fShade(dc, ex, ey, wx, wy, 2.0, 1.4, skin);
        fShade(dc, shx, shy, ex, ey, 2.6, 1.9, skin);
        // sleeve over the top of the upper arm, deltoid as the shoulder cap
        fShade(dc, shx, shy, shx + (ex - shx) * N_SLEEVE, shy + (ey - shy) * N_SLEEVE, 2.9, 2.4, shirt);
        var lxf = -_m;                          // figure-x sign of the lit side
        var dx = side * 10.6;
        var dy = 27.4 + lift;
        fDot(dc, dx, dy, dx, 3.4, shirt[0]);
        fDot(dc, dx + lxf * 0.8, dy + 0.8, dx, 2.5, shirt[1]);
        if (side < 0 && (_muscle & M_SHLD_N) != 0) {
            fDot(dc, dx, dy, dx, 3.0, N_MUSCLE[1]);
            fDot(dc, dx + lxf * 0.9, dy + 0.9, dx, 1.2, N_MUSCLE[2]);
        }
    }

    // ---- Front view with legs ------------------------------------------------
    // Mirrors front_leg() / front_leg_capsules() / natural_front_legs() in
    // tools/motion/motion_model.py. Bust units (waist = 0). Pose reuse beyond
    // the bust: p[8] near-leg abduction (deg, + = out to the screen left),
    // p[9] near knee bend, p[10] far-leg abduction, p[11] far knee bend.
    static const FL_HIP_X = 4.6;
    static const FL_HIP_Y = -4.0;
    static const FL_THIGH = 23.0;
    static const FL_SHIN = 22.0;
    static const FL_SHOE_DROP = 1.8;
    static const FL_SHOE_W0 = 2.0;
    static const FL_SHOE_W1 = 2.4;
    static const FL_FLOOR = -53.2;     // FL_HIP_Y - FL_THIGH - FL_SHIN - FL_SHOE_DROP - FL_SHOE_W1
    static const FL_SHORTS = 0.5;
    static const FL_PELVIS = [-7.4, 0.4, 7.4, 0.4, 7.0, -6.0, -7.0, -6.0];
    static const FL_SHOE = 0;
    static const FL_SHIN_P = 1;
    static const FL_THIGH_P = 2;
    static const FL_SHORTS_P = 3;

    //! Fixed depth of one leg: near side -1, far side +1.
    hidden function legK(side) as Void {
        _lk = (side > 0) ? F_FAR_K : F_NEAR_K;
        _lr = (side > 0) ? F_FAR_K + 0.2 : 1.0;
    }

    //! Joints of one leg into _fl (figure units, before projection).
    hidden function frontLeg(p as Array, side) as Void {
        var abd = (side < 0) ? p[8] : p[10];
        var bend = (side < 0) ? p[9] : p[11];
        var th = Math.toRadians(-90.0 + side * abd);
        var ux = Math.cos(th);
        var uy = Math.sin(th);
        var sl = FL_SHIN * Math.cos(Math.toRadians(bend));
        _fl[0] = side * FL_HIP_X;
        _fl[1] = FL_HIP_Y;
        _fl[2] = _fl[0] + FL_THIGH * ux;
        _fl[3] = _fl[1] + FL_THIGH * uy;
        _fl[4] = _fl[2] + sl * ux;
        _fl[5] = _fl[3] + sl * uy;
        _fl[6] = _fl[4];
        _fl[7] = _fl[5] - FL_SHOE_DROP;
        _fl[8] = ux;
        _fl[9] = uy;
    }

    hidden function flCap(i as Number, ax, ay, bx, by, w0, w1, part as Number, ends as Number) as Void {
        var k = 8 * i;
        _flc[k] = ax;
        _flc[k + 1] = ay;
        _flc[k + 2] = bx;
        _flc[k + 3] = by;
        _flc[k + 4] = w0;
        _flc[k + 5] = w1;
        _flc[k + 6] = part;
        _flc[k + 7] = ends;
    }

    //! Capsules of one leg into _flc: shoe, shin, thigh, shorts. ends: 1 = round
    //! cap at a, 2 = at b; a joint the next capsule's cap covers stays open.
    hidden function frontLegCaps(p as Array, side) as Void {
        frontLeg(p, side);
        flCap(0, _fl[4], _fl[5], _fl[6], _fl[7], FL_SHOE_W0, FL_SHOE_W1, FL_SHOE, 2);
        flCap(1, _fl[2], _fl[3], _fl[4], _fl[5], 2.9, 1.7, FL_SHIN_P, 2);
        flCap(2, _fl[0], _fl[1], _fl[2], _fl[3], 4.4, 3.0, FL_THIGH_P, 2);
        flCap(3, _fl[0], _fl[1], _fl[0] + (_fl[2] - _fl[0]) * FL_SHORTS, _fl[1] + (_fl[3] - _fl[1]) * FL_SHORTS,
            4.9, 4.1, FL_SHORTS_P, 3);
    }

    //! Shaded leg capsule (fShade with open ends; flat: base and lit halves only).
    hidden function flShade(dc as Graphics.Dc, i as Number, mat as Array, flat as Boolean) as Void {
        var k = 8 * i;
        var ax = _flc[k];
        var ay = _flc[k + 1];
        var bx = _flc[k + 2];
        var by = _flc[k + 3];
        var w0 = _flc[k + 4];
        var w1 = _flc[k + 5];
        var ends = _flc[k + 7];
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln <= 0) {
            ln = 1.0;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        var sg = nLitLeft(nx, ny) ? 1.0 : -1.0;
        var lx = sg * nx;
        var ly = sg * ny;
        if ((ends & 1) != 0) {
            fDot(dc, ax, ay, ax, w0, mat[0]);
            if (!flat) {
                fDot(dc, ax + lx * w0 * 0.3, ay + ly * w0 * 0.3, ax, w0 * 0.7, mat[1]);
            }
        }
        if ((ends & 2) != 0) {
            fDot(dc, bx, by, bx, w1, mat[0]);
            if (!flat) {
                fDot(dc, bx + lx * w1 * 0.3, by + ly * w1 * 0.3, bx, w1 * 0.7, mat[1]);
            }
        }
        fSet(_q4a[0], ax + lx * w0, ay + ly * w0);
        fSet(_q4a[1], bx + lx * w1, by + ly * w1);
        fSet(_q4a[2], bx - lx * w1, by - ly * w1);
        fSet(_q4a[3], ax - lx * w0, ay - ly * w0);
        fSet(_q4b[0], ax + lx * w0, ay + ly * w0);
        fSet(_q4b[1], bx + lx * w1, by + ly * w1);
        fSet(_q4b[2], bx - lx * w1 * N_INNER, by - ly * w1 * N_INNER);
        fSet(_q4b[3], ax - lx * w0 * N_INNER, ay - ly * w0 * N_INNER);
        dc.setColor(mat[0], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4a);
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4b);
        if (!flat) {
            fSet(_q4c[0], ax + lx * w0 * N_BAND1, ay + ly * w0 * N_BAND1);
            fSet(_q4c[1], bx + lx * w1 * N_BAND1, by + ly * w1 * N_BAND1);
            fSet(_q4c[2], bx + lx * w1 * N_BAND0, by + ly * w1 * N_BAND0);
            fSet(_q4c[3], ax + lx * w0 * N_BAND0, ay + ly * w0 * N_BAND0);
            dc.setColor(mat[2], Graphics.COLOR_TRANSPARENT);
            dc.fillPolygon(_q4c);
        }
    }

    //! Legs and hips for the classic / X-ray front figure (body silhouette).
    hidden function frontLegs(dc as Graphics.Dc, p as Array) as Void {
        for (var side = 1; side >= -1; side -= 2) {
            frontLegCaps(p, side);
            legK(side);
            for (var i = 0; i < 4; i++) {
                var k = 8 * i;
                var thigh = side < 0 && (_flc[k + 6] == FL_THIGH_P || _flc[k + 6] == FL_SHORTS_P);
                ink(dc, thigh ? color(Skeleton.PART_THIGH_N, C_NEAR) : C_NEAR);
                fCapsule(dc, _flc[k], _flc[k + 1], _flc[k + 2], _flc[k + 3], _flc[k + 4], _flc[k + 5]);
            }
        }
        _lk = 0.0;
        ink(dc, color(1, C_NEAR));
        poly(dc, [fp(FL_PELVIS[0], FL_PELVIS[1]), fp(FL_PELVIS[2], FL_PELVIS[3]),
            fp(FL_PELVIS[4], FL_PELVIS[5]), fp(FL_PELVIS[6], FL_PELVIS[7])]);
    }

    //! Natural style: contact shadows, legs, shorts and hip muscles under the bust.
    hidden function nFrontLegs(dc as Graphics.Dc, p as Array) as Void {
        var lxf = -_m;
        dc.setColor(N_GROUND, Graphics.COLOR_TRANSPARENT);
        for (var side = 1; side >= -1; side -= 2) {
            frontLeg(p, side);
            legK(side);
            if (_roll == 0.0 && _fl[7] - FL_SHOE_W1 < FL_FLOOR + 1.5) {
                dc.fillEllipse(sx(_fl[6] * _lk).toNumber(), (sy(FL_FLOOR) + 0.6 * _scale).toNumber(),
                    ((FL_SHOE_W1 + 1.2) * _lr * _scale).toNumber(), nRad(1.4));
            }
        }
        for (var side = 1; side >= -1; side -= 2) {      // far leg first, near leg in front
            var near = side < 0;
            frontLegCaps(p, side);
            legK(side);
            for (var i = 0; i < 4; i++) {
                var part = _flc[8 * i + 6];
                var mat = (part == FL_SHOE) ? (near ? N_SHOE : N_SHOE_F)
                    : ((part == FL_SHORTS_P) ? (near ? N_SHORTS : N_SHORTS_F) : (near ? N_SKIN : N_SKIN_F));
                flShade(dc, i, mat, !near);
            }
        }
        // hips / shorts top, under the shirt
        _lk = 0.0;
        for (var i = 0; i < 4; i++) {
            fSet(_q4a[i], FL_PELVIS[2 * i], FL_PELVIS[2 * i + 1]);
        }
        dc.setColor(N_SHORTS[0], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4a);
        fSet(_q4b[0], lxf * 7.4, 0.4);
        fSet(_q4b[1], -lxf * 7.4 * N_INNER, 0.4);
        fSet(_q4b[2], -lxf * 7.0 * N_INNER, -6.0);
        fSet(_q4b[3], lxf * 7.0, -6.0);
        dc.setColor(N_SHORTS[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_q4b);
        // target muscles on the near leg: adductors (inner thigh), glute medius (outer hip)
        if ((_muscle & M_ADD_N) != 0) {
            frontLeg(p, -1);
            legK(-1);
            var ux = _fl[8];
            var uy = _fl[9];
            var ix = -uy;                                  // toward the body's midline
            var iy = ux;
            fShade(dc, _fl[0] + ux * FL_THIGH * 0.22 + ix * 1.9, _fl[1] + uy * FL_THIGH * 0.22 + iy * 1.9,
                _fl[0] + ux * FL_THIGH * 0.78 + ix * 1.3, _fl[1] + uy * FL_THIGH * 0.78 + iy * 1.3, 2.0, 1.2, N_MUSCLE);
            _lk = 0.0;
        }
        if ((_muscle & M_GLUTE_N) != 0) {
            fSet(_q4a[0], -(FL_HIP_X + 2.3), FL_HIP_Y + 2.6);
            dc.setColor(N_MUSCLE[1], Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(_q4a[0][0], _q4a[0][1], nRad(2.5));
            dc.setColor(N_MUSCLE[2], Graphics.COLOR_TRANSPARENT);
            dc.fillCircle((_q4a[0][0] + N_LX * 0.9 * _scale).toNumber(), (_q4a[0][1] + N_LY * 0.9 * _scale).toNumber(), nRad(1.0));
        }
    }

    hidden function drawBustNatural(dc as Graphics.Dc, p as Array) as Void {
        var tilt = p[0];
        var ll = p[1];
        var lr = p[2];
        var shrug = 0.8 * ((ll > lr) ? ll : lr);
        var rFront = p[7] > 0.5;
        var lxf = -_m;
        if (!rFront) {
            nBustArm(dc, 1, lr, p[5], p[6], false);
        }
        // torso: left edge up, trapezius to the neck, then the right side down
        var n = F_TORSO_Y.size();
        for (var i = 0; i < n; i++) {
            fSet(_bT[i], -F_TORSO_W[i], F_TORSO_Y[i] + F_TORSO_LIFT[i] * ll);
            fSet(_bT[2 * n + 5 - i], F_TORSO_W[i], F_TORSO_Y[i] + F_TORSO_LIFT[i] * lr);
        }
        fSet(_bT[n], -9.0, 31.4 + ll);
        fSet(_bT[n + 1], -5.6, 32.6 + 0.6 * shrug);
        fSet(_bT[n + 2], -2.5, 33.4 + shrug);
        fSet(_bT[n + 3], 2.5, 33.4 + shrug);
        fSet(_bT[n + 4], 5.6, 32.6 + 0.6 * shrug);
        fSet(_bT[n + 5], 9.0, 31.4 + lr);
        dc.setColor(N_SHIRT[0], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_bT);
        // lit part: from the lit edge to just past the centre line, then a band
        var lift = (lxf < 0) ? ll : lr;
        for (var i = 0; i < n; i++) {
            var y = F_TORSO_Y[i] + F_TORSO_LIFT[i] * lift;
            var w = F_TORSO_W[i];
            fSet(_tB[i], lxf * w, y);
            fSet(_tB[2 * n - 1 - i], -lxf * w * N_INNER, y);
            fSet(_tC[i], lxf * w * N_BAND1, y);
            fSet(_tC[2 * n - 1 - i], lxf * w * N_BAND0, y);
        }
        dc.setColor(N_SHIRT[1], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_tB);
        dc.setColor(N_SHIRT[2], Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_tC);
        if ((_muscle & M_CHEST) != 0) {
            for (var sd = -1; sd <= 1; sd += 2) {
                for (var k = 0; k < 8; k++) {
                    var a = Math.toRadians(k * 45.0);
                    fSet(_q8[k], sd * (4.6 + 3.4 * Math.cos(a)), 23.2 + 2.6 * Math.sin(a));
                }
                dc.setColor((sd < 0) ? N_MUSCLE[1] : N_MUSCLE_F[1], Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon(_q8);
                fSet(_q4a[0], sd * 2.4, 24.6);
                fSet(_q4a[1], sd * 6.6, 24.2);
                dc.setColor(N_MUSCLE[2], Graphics.COLOR_TRANSPARENT);
                dc.drawLine(_q4a[0][0], _q4a[0][1], _q4a[1][0], _q4a[1][1]);
            }
        }
        if ((_muscle & M_ABS) != 0) {
            for (var sd = -1; sd <= 1; sd += 2) {
                for (var k = 0; k < 8; k++) {
                    var a = Math.toRadians(k * 45.0);
                    fSet(_q8[k], sd * (2.7 + 1.9 * Math.cos(a)), 12.5 + 6.5 * Math.sin(a));
                }
                dc.setColor((sd < 0) ? N_MUSCLE[1] : N_MUSCLE_F[1], Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon(_q8);
                fSet(_q4a[0], sd * 1.6, 12.5);
                fSet(_q4a[1], sd * 3.8, 12.5);
                dc.setColor(N_MUSCLE[2], Graphics.COLOR_TRANSPARENT);
                dc.drawLine(_q4a[0][0], _q4a[0][1], _q4a[1][0], _q4a[1][1]);
            }
        }
        var neckOn = (_muscle & M_NECK) != 0;
        if (neckOn) {
            for (var sd = -1; sd <= 1; sd += 2) {
                var lf = (sd < 0) ? ll : lr;
                fSet(_nWaist[0], sd * 2.5, 33.4 + shrug);
                fSet(_nWaist[1], sd * 5.6, 32.6 + 0.6 * shrug);
                fSet(_nWaist[2], sd * 9.0, 31.4 + lf);
                fSet(_nWaist[3], sd * 9.4, 29.0 + lf);
                fSet(_nWaist[4], sd * 5.0, 30.0 + 0.6 * shrug);
                fSet(_nWaist[5], sd * 2.2, 30.6 + shrug);
                dc.setColor((sd < 0) ? N_MUSCLE[1] : N_MUSCLE_F[1], Graphics.COLOR_TRANSPARENT);
                dc.fillPolygon(_nWaist);
            }
        }
        // neck, skull, jaw, nose rotate with the head tilt around the neck base
        var py = 31.0 + shrug;
        var n0 = fRot(0.0, py, tilt, py);
        var n1 = fRot(0.0, py + 6.0, tilt, py);
        fShade(dc, n0[0], n0[1], n1[0], n1[1], 2.4, 2.1, neckOn ? N_MUSCLE : N_SKIN);
        var jaw = fRot(-1.0, py + 8.2, tilt, py);
        var skull = fRot(0.0, py + 11.5, tilt, py);
        var nose = fRot(-5.4, py + 10.6, tilt, py);
        var lx = N_LX * _scale;
        var ly = N_LY * _scale;
        dc.setColor(N_SKIN[0], Graphics.COLOR_TRANSPARENT);
        fSet(_q4a[0], jaw[0], jaw[1]);
        fSet(_q4a[1], skull[0], skull[1]);
        fSet(_q4a[2], nose[0], nose[1]);
        dc.fillCircle(_q4a[0][0], _q4a[0][1], nRad(3.9));
        dc.fillCircle(_q4a[1][0], _q4a[1][1], nRad(6.0));
        dc.fillCircle(_q4a[2][0], _q4a[2][1], nRad(1.2));
        dc.setColor(N_SKIN[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((_q4a[0][0] + lx * 0.9).toNumber(), (_q4a[0][1] + ly * 0.9).toNumber(), nRad(3.9 * 0.8));
        dc.fillCircle((_q4a[1][0] + lx * 0.9).toNumber(), (_q4a[1][1] + ly * 0.9).toNumber(), nRad(6.0 * 0.8));
        dc.setColor(N_SKIN[2], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((_q4a[1][0] + lx * 2.4).toNumber(), (_q4a[1][1] + ly * 2.4).toNumber(), nRad(6.0 * 0.32));
        // hair: cap over the crown and the back of the head (the face looks to
        // figure -x), turned with the head tilt around the skull centre
        var tr = Math.toRadians(tilt);
        var hc = Math.cos(tr);
        var hs = Math.sin(tr);
        for (var k = 0; k < 10; k++) {
            var hx = 0.6;
            var hy = 1.8;
            if (k < 9) {
                var a = Math.toRadians(-35.0 + 21.0 * k);
                hx = 6.2 * Math.cos(a);
                hy = 6.2 * Math.sin(a);
            }
            fSet(_nHair[k], skull[0] + hx * hc - hy * hs, skull[1] + hx * hs + hy * hc);
        }
        dc.setColor(N_HAIR, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon(_nHair);
        nLines(dc, _nHair, 5, 8, N_HAIR_HI, 1);
        // arms in front of the torso, each with a thin dark gap
        nBustArm(dc, -1, ll, p[3], p[4], true);
        if (rFront) {
            nBustArm(dc, 1, lr, p[5], p[6], true);
        }
    }

    // ---- Sore-spot body map ----------------------------------------------------
    // The natural standing figure (front view with legs) with one area in the
    // target-muscle red; areas behind the body turn the figure around (hair over
    // the face). Mirrors body_map() in tools/motion/motion_model.py. Region order
    // matches SoreMap.masks(): neck, shoulders & arms, back, hips, glutes, quads,
    // hamstrings, calves, feet & ankles.
    static const BM_POSE = [0.0, 0.0, 0.0, -97.6, -92.5, -82.4, -87.5, 0.0, 4.0, 0.0, 4.0, 0.0, 0.0, 0.0, 0.0];
    static const BM_CAM = [-2.5, -3.2, 1.62];    // figure x / y at the centre, 390-grid px per figure unit
    static const BM_CY = 176;                    // centre y on the 390 grid

    //! True when the region is drawn from behind (back, glutes, hamstrings, calves).
    static function bodyMapBack(region as Number) as Boolean {
        return region == 2 || region == 4 || region == 6 || region == 7;
    }

    //! Draw the body map centred at (cx, cy); pxScale = screen px per 390-px unit.
    function drawBodyMap(dc as Graphics.Dc, cx as Number, cy as Number, pxScale, region as Number) as Void {
        var p = BM_POSE;
        _camX = BM_CAM[0];
        _camY = BM_CAM[1];
        _scale = BM_CAM[2] * pxScale;
        _px = pxScale;
        _cx = cx;
        _cy = cy;
        _mirror = false;
        _m = 1.0;
        _legs = true;
        _floorY = FL_FLOOR;
        _lk = 0.0;
        _roll = 0.0;
        _muscle = (region == 0) ? M_NECK : ((region == 1) ? (M_SHLD_N | M_CHEST) : 0);
        var aa = (dc has :setAntiAlias);
        if (aa) {
            dc.setAntiAlias(true);
        }
        nFrontLegs(dc, p);
        drawBustNatural(dc, p);
        if (bodyMapBack(region)) {
            // seen from behind: hair over the whole skull
            fSet(_q4a[0], -0.3, 42.5);
            var hx = _q4a[0][0];
            var hy = _q4a[0][1];
            dc.setColor(N_HAIR, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(hx, hy, nRad(6.5));
            for (var i = 0; i < 4; i++) {
                var a = Math.toRadians(110.0 + 25.0 * i);
                _q4b[i][0] = (hx + 5.2 * _scale * Math.cos(a)).toNumber();
                _q4b[i][1] = (hy - 5.2 * _scale * Math.sin(a)).toNumber();
            }
            nLines(dc, _q4b, 0, 3, N_HAIR_HI, 1);
        }
        for (var side = 1; side >= -1; side -= 2) {     // far side first
            var mat = (side < 0) ? N_MUSCLE : N_MUSCLE_F;
            frontLeg(p, side);
            var hipX = _fl[0];
            var hipY = _fl[1];
            var knX = _fl[2];
            var knY = _fl[3];
            var anX = _fl[4];
            var anY = _fl[5];
            var toX = _fl[6];
            var toY = _fl[7];
            var ux = _fl[8];
            var uy = _fl[9];
            _lk = 0.0;
            if (region == 1) {
                // far deltoid (the near one is M_SHLD_N), forearms of both arms
                if (side > 0) {
                    fDot(dc, 10.6, 27.4, 10.6, 3.0, N_MUSCLE_F[1]);
                }
                var ua = Math.toRadians((side < 0) ? p[3] : p[5]);
                var fa = Math.toRadians((side < 0) ? p[4] : p[6]);
                var ex = side * 11.4 + F_UARM * Math.cos(ua);
                var ey = 27.5 + F_UARM * Math.sin(ua);
                fShade(dc, ex, ey, ex + F_FARM * 0.8 * Math.cos(fa), ey + F_FARM * 0.8 * Math.sin(fa), 1.8, 1.2, mat);
            } else if (region == 2) {
                // lats and the long back muscles beside the spine
                fShade(dc, side * 4.6, 26.5, side * 2.6, 4.0, 3.0, 1.6, mat);
            } else if (region == 3) {
                // hip flexors in the hip crease, adductors on the inner thigh
                fShade(dc, side * 6.2, -0.6, side * 2.2, -6.8, 1.9, 1.5, mat);
                var ix = side * uy;                          // toward the midline
                var iy = -side * ux;
                legK(side);
                fShade(dc, hipX + ux * FL_THIGH * 0.22 + ix * 1.9, hipY + uy * FL_THIGH * 0.22 + iy * 1.9,
                    hipX + ux * FL_THIGH * 0.78 + ix * 1.3, hipY + uy * FL_THIGH * 0.78 + iy * 1.3, 2.0, 1.2, mat);
            } else if (region == 4) {
                fShade(dc, side * 3.7, -0.8, side * 4.3, -6.4, 3.4, 3.1, mat);
            } else if (region == 5 || region == 6) {
                var t0 = (region == 5) ? 0.25 : 0.3;
                var t1 = (region == 5) ? 0.92 : 0.9;
                legK(side);
                fShade(dc, hipX + ux * FL_THIGH * t0, hipY + uy * FL_THIGH * t0,
                    hipX + ux * FL_THIGH * t1, hipY + uy * FL_THIGH * t1, 3.0, 2.0, mat);
            } else if (region == 7) {
                legK(side);
                fShade(dc, knX + ux * FL_SHIN * 0.12, knY + uy * FL_SHIN * 0.12,
                    knX + ux * FL_SHIN * 0.62, knY + uy * FL_SHIN * 0.62, 2.6, 1.8, mat);
            } else if (region == 8) {
                legK(side);
                fShade(dc, knX + ux * FL_SHIN * 0.6, knY + uy * FL_SHIN * 0.6, anX, anY, 1.6, 1.4, mat);
                fShade(dc, anX, anY, toX, toY, FL_SHOE_W0, FL_SHOE_W1, mat);
            }
            _lk = 0.0;
        }
        _muscle = 0;
        _legs = false;
        if (aa) {
            dc.setAntiAlias(false);
        }
    }

    hidden function color(part as Number, base as Number) as Number {
        return ((_highlight & part) != 0) ? Theme.GREEN : base;
    }

    hidden function setPt(pt as Array, x, y) as Void {
        pt[0] = x.toNumber();
        pt[1] = y.toNumber();
    }

    // ---- Equipment (custom workouts) -----------------------------------------
    // def[:equip] = [kind, attach, both]. Far pieces are drawn before the
    // figure, near pieces after it. Mirrors equip_ops in tools/motion/motion_model.py.
    const EQ_BARBELL = 1;
    const EQ_DB = 2;
    const EQ_DB_END = 3;
    const EQ_KB = 4;
    const EQ_KB_SWING = 5;
    const EQ_BALL = 6;
    const EQ_PLATE = 7;
    const EQ_BAND = 8;
    const EQ_BAR = 9;
    const EQ_SWISS = 10;
    const EQ_SLED = 11;
    const EQ_SANDBAG = 12;
    const AT_HANDS = 0;
    const AT_BACK = 1;
    const AT_FRONT = 2;
    const EQ_IRON = [0x202428, 0x3B4249, 0x5E6870];
    const EQ_IRON_F = [0x14171A, 0x23282D, 0x30373D];
    const EQ_HUB = 0x9AA3AB;
    const EQ_LEATHER = [0x3A2C22, 0x5E4636, 0x80624D];
    const EQ_BALL_SW = [0x2C3A44, 0x46596A, 0x68808F];
    const EQ_BAND_N = 0xD9783A;
    const EQ_BAND_F = 0x8A4E28;
    const EQ_SAND = [0x3D3A26, 0x5E5A3A, 0x7E7A52];

    //! Where a piece sits, in figure units: wrist, upper back, front of the
    //! shoulders or the elbow.
    hidden function eqPoint(p as Array, att as Number, near as Boolean) as Array {
        var wr = near ? Skeleton.J_WRIST_N : Skeleton.J_WRIST_F;
        if (att == AT_HANDS) {
            return [_j[2 * wr], _j[2 * wr + 1]];
        }
        var a = p[Skeleton.P_TORSO] * Skeleton.DEG;
        var tx = Math.cos(a);
        var ty = Math.sin(a);
        var bx = -ty;
        var by = tx;
        var shx = _j[2 * Skeleton.J_SHOULDER];
        var shy = _j[2 * Skeleton.J_SHOULDER + 1];
        if (att == AT_BACK) {
            return [shx + bx * 4.6 + tx * 1.2, shy + by * 4.6 + ty * 1.2];
        }
        if (att == AT_FRONT) {
            return [shx - bx * 4.4 + tx * 0.6, shy - by * 4.4 + ty * 0.6];
        }
        var el = near ? Skeleton.J_ELBOW_N : Skeleton.J_ELBOW_F;
        return [_j[2 * el] - bx * 1.6, _j[2 * el + 1] - by * 1.6];
    }

    //! Shaded disc (plate, dumbbell head, ball) at (x, y) figure units.
    hidden function eqDisc(dc as Graphics.Dc, x, y, r, mat as Array, hub as Boolean) as Void {
        var cx = sx(x);
        var cy = sy(y);
        var s = _scale;
        dc.setColor(mat[0], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(cx.toNumber(), cy.toNumber(), nRad(r));
        dc.setColor(mat[1], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((cx + N_LX * r * 0.14 * s).toNumber(), (cy + N_LY * r * 0.14 * s).toNumber(), nRad(r * 0.8));
        dc.setColor(mat[2], Graphics.COLOR_TRANSPARENT);
        dc.fillCircle((cx + N_LX * r * 0.42 * s).toNumber(), (cy + N_LY * r * 0.42 * s).toNumber(), nRad(r * 0.22));
        if (hub) {
            dc.setColor(EQ_HUB, Graphics.COLOR_TRANSPARENT);
            dc.fillCircle(cx.toNumber(), cy.toNumber(), nRad((r * 0.16 > 0.6) ? r * 0.16 : 0.6));
        }
    }

    hidden function eqLine(dc as Graphics.Dc, c as Number, pen as Number, ax, ay, bx, by) as Void {
        dc.setColor(c, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen < 1 ? 1 : pen);
        dc.drawLine(sx(ax).toNumber(), sy(ay).toNumber(), sx(bx).toNumber(), sy(by).toNumber());
        dc.setPenWidth(1);
    }

    //! One piece [kind, attach, both] or several [[...], [...]] (e.g. swiss ball + dumbbells).
    hidden function drawEquip(dc as Graphics.Dc, eq as Array, p as Array, far as Boolean) as Void {
        if (eq.size() > 0 && eq[0] instanceof Array) {
            for (var i = 0; i < eq.size(); i++) {
                drawEquipOne(dc, eq[i] as Array, p, far);
            }
            return;
        }
        drawEquipOne(dc, eq, p, far);
    }

    hidden function drawEquipOne(dc as Graphics.Dc, eq as Array, p as Array, far as Boolean) as Void {
        var kind = eq[0];
        var att = eq[1];
        var both = eq[2] != 0;
        if (kind == EQ_SWISS) {
            // between the back and the wall
            if (far) {
                var a = p[Skeleton.P_TORSO] * Skeleton.DEG;
                var tx = Math.cos(a);
                var ty = Math.sin(a);
                var mx = _j[2 * Skeleton.J_HIP] + tx * 13.0;
                var my = _j[2 * Skeleton.J_HIP + 1] + ty * 13.0;
                eqDisc(dc, mx - ty * 15.0, my + tx * 15.0, 11.0, EQ_BALL_SW, false);
            }
            return;
        }
        if (kind == EQ_SLED) {
            // leg press platform under the near sole, square to the shin
            if (!far) {
                var hx = _j[2 * Skeleton.J_HEEL_N];
                var hy = _j[2 * Skeleton.J_HEEL_N + 1];
                var dx = _j[2 * Skeleton.J_TOE_N] - hx;
                var dy = _j[2 * Skeleton.J_TOE_N + 1] - hy;
                var ln = Math.sqrt(dx * dx + dy * dy);
                if (ln < 0.01) {
                    ln = 1.0;
                }
                var ux = dx / ln;
                var uy = dy / ln;
                eqLine(dc, EQ_IRON[1], 4, hx - ux * 3 + uy * 1.6, hy - uy * 3 - ux * 1.6,
                    hx + dx + ux * 3 + uy * 1.6, hy + dy + uy * 3 - ux * 1.6);
            }
            return;
        }
        if (kind == EQ_BAND) {
            if (!far || both) {
                var wr = far ? Skeleton.J_WRIST_F : Skeleton.J_WRIST_N;
                var toe = far ? Skeleton.J_TOE_F : Skeleton.J_TOE_N;
                var heel = far ? Skeleton.J_HEEL_F : Skeleton.J_HEEL_N;
                var fy = _j[2 * toe + 1] < _j[2 * heel + 1] ? _j[2 * toe + 1] : _j[2 * heel + 1];
                eqLine(dc, far ? EQ_BAND_F : EQ_BAND_N, 2, (_j[2 * toe] + _j[2 * heel]) / 2.0, fy + 0.4,
                    _j[2 * wr], _j[2 * wr + 1]);
            }
            return;
        }
        if (far && !both) {
            return;
        }
        var mat = far ? EQ_IRON_F : EQ_IRON;
        var c = eqPoint(p, att, !far);
        if (kind == EQ_BARBELL) {
            if (!far) {
                eqDisc(dc, c[0], c[1], 9.5, EQ_IRON, true);   // the far plate hides behind it
            }
        } else if (kind == EQ_BAR) {
            if (!far) {
                dc.setColor(EQ_IRON[0], Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(sx(c[0]).toNumber(), sy(c[1]).toNumber(), nRad(1.7));
                dc.setColor(EQ_HUB, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(sx(c[0]).toNumber(), sy(c[1]).toNumber(), nRad(0.8));
            }
        } else if (kind == EQ_PLATE) {
            if (!far) {
                eqDisc(dc, c[0], c[1], 7.0, EQ_IRON, true);
            }
        } else if (kind == EQ_DB_END) {
            eqDisc(dc, c[0], c[1], 3.4, mat, !far);
        } else if (kind == EQ_DB) {
            eqDisc(dc, c[0] - 3.6, c[1], 2.5, mat, false);
            eqDisc(dc, c[0] + 3.6, c[1], 2.5, mat, false);
            eqLine(dc, mat[1], (1.6 * _scale + 0.5).toNumber(), c[0] - 3.6, c[1], c[0] + 3.6, c[1]);
        } else if (kind == EQ_KB || kind == EQ_KB_SWING) {
            var dx = 0.0;
            var dy = -1.0;
            if (kind == EQ_KB_SWING) {
                var fa = (far ? p[Skeleton.P_FAF] : p[Skeleton.P_FAN]) + _handBend;
                dx = Math.cos(fa * Skeleton.DEG);
                dy = Math.sin(fa * Skeleton.DEG);
            }
            eqLine(dc, mat[0], (1.4 * _scale + 0.5).toNumber(), c[0] + dx * 0.6, c[1] + dy * 0.6,
                c[0] + dx * 3.0, c[1] + dy * 3.0);
            eqDisc(dc, c[0] + dx * 5.6, c[1] + dy * 5.6, 4.2, mat, false);
        } else if (kind == EQ_BALL) {
            if (!far) {
                var fb = (p[Skeleton.P_FAN] + _handBend) * Skeleton.DEG;
                eqDisc(dc, c[0] + Math.cos(fb) * 2.8, c[1] + Math.sin(fb) * 2.8, 5.0, EQ_LEATHER, false);
            }
        } else if (kind == EQ_SANDBAG) {
            if (!far) {
                var ex = sx(c[0]);
                var ey = sy(c[1]);
                dc.setColor(EQ_SAND[0], Graphics.COLOR_TRANSPARENT);
                dc.fillEllipse(ex.toNumber(), ey.toNumber(), nRad(7.0), nRad(3.6));
                dc.setColor(EQ_SAND[1], Graphics.COLOR_TRANSPARENT);
                dc.fillEllipse((ex + N_LX * _scale).toNumber(), (ey + N_LY * _scale).toNumber(), nRad(5.8), nRad(2.8));
            }
        }
    }

    hidden function drawProps(dc as Graphics.Dc, def) as Void {
        var props = def[:props];
        var xr = _xray && _style != SKELETAL && !_natural;
        dc.setColor(xr ? X_SCENE : C_PROP, Graphics.COLOR_TRANSPARENT);
        if ((props & 1) != 0) {
            var fh = (def[:floorHalf] != null) ? def[:floorHalf] : 40.0;
            var x0 = sx(_camX - fh).toNumber();
            var x1 = sx(_camX + fh).toNumber();
            var fy = sy(_floorY).toNumber();
            if (xr) {
                // dotted floor
                var lo = (x0 < x1) ? x0 : x1;
                var hi = (x0 < x1) ? x1 : x0;
                for (var x = lo; x <= hi; x += 3) {
                    dc.drawPoint(x, fy);
                }
            } else {
                dc.setPenWidth(2);
                dc.drawLine(x0, fy, x1, fy);
            }
        }
        if ((props & 2) != 0 && def[:wallX] != null) {
            var wy = (def[:wallY] != null) ? def[:wallY] : [56.0, 90.0];
            var wx = sx(def[:wallX]).toNumber();
            var w0 = sy(wy[0]).toNumber();
            var w1 = sy(wy[1]).toNumber();
            dc.setPenWidth(xr ? 2 : 3);
            dc.drawLine(wx, w0, wx, w1);
            if (xr) {
                // measuring ticks on the room side of the wall
                dc.setPenWidth(1);
                var side = _mirror ? -1 : 1;
                var top = (w0 < w1) ? w0 : w1;
                var bot = (w0 < w1) ? w1 : w0;
                var i = 0;
                for (var y = bot - 2; y >= top + 1; y -= 4) {
                    var len = (i % 4 == 0) ? 4 : 2;
                    dc.drawLine(wx + side, y, wx + side * (1 + len), y);
                    i++;
                }
            }
        }
        // Chair / stool: [seatX0, seatX1, seatY, backX (or seatX0 with backTop 0), backTop]
        if ((props & 4) != 0 && def[:chair] != null) {
            var c = def[:chair];
            dc.setPenWidth(3);
            dc.drawLine(sx(c[0]).toNumber(), sy(c[2]).toNumber(), sx(c[1]).toNumber(), sy(c[2]).toNumber());
            dc.setPenWidth(2);
            dc.drawLine(sx(c[0] + 1.5).toNumber(), sy(c[2]).toNumber(), sx(c[0] + 1.5).toNumber(), sy(0).toNumber());
            dc.drawLine(sx(c[1] - 1.5).toNumber(), sy(c[2]).toNumber(), sx(c[1] - 1.5).toNumber(), sy(0).toNumber());
            if (c[4] > c[2]) {
                dc.setPenWidth(3);
                dc.drawLine(sx(c[3]).toNumber(), sy(c[2]).toNumber(), sx(c[3]).toNumber(), sy(c[4]).toNumber());
            }
        }
        // Bench: pad outline [x0, y0, x1, y1, ...] (flat, incline or decline) and
        // legs [x, yTop, ...] that stand on the floor
        if ((props & 8) != 0 && def[:bench] != null) {
            var b = def[:bench];
            dc.setPenWidth(3);
            for (var i = 2; i + 1 < b.size(); i += 2) {
                dc.drawLine(sx(b[i - 2]).toNumber(), sy(b[i - 1]).toNumber(), sx(b[i]).toNumber(), sy(b[i + 1]).toNumber());
            }
            var legs = def[:benchLegs];
            if (legs != null) {
                dc.setPenWidth(2);
                for (var i = 0; i + 1 < legs.size(); i += 2) {
                    dc.drawLine(sx(legs[i]).toNumber(), sy(legs[i + 1]).toNumber(), sx(legs[i]).toNumber(), sy(0).toNumber());
                }
            }
        }
        // Balls on the floor or a bench: [x, y, r, kind, ...] centre and radius;
        // kind 0 swiss ball, 1 bosu (dome up), 2 medicine ball
        if ((props & 16) != 0 && def[:balls] != null) {
            var bl = def[:balls];
            for (var i = 0; i + 3 < bl.size(); i += 4) {
                var kind = bl[i + 3].toNumber();
                if (kind == 1) {
                    var pts = [];
                    for (var q = 0; q <= 12; q++) {
                        var ang = Math.PI * q / 12.0;
                        pts.add([sx(bl[i] + bl[i + 2] * Math.cos(ang)), sy(bl[i + 1] + bl[i + 2] * Math.sin(ang))]);
                    }
                    dc.setColor(EQ_BALL_SW[1], Graphics.COLOR_TRANSPARENT);
                    dc.fillPolygon(pts);
                    dc.setColor(xr ? X_SCENE : C_PROP, Graphics.COLOR_TRANSPARENT);
                    dc.setPenWidth(3);
                    dc.drawLine(sx(bl[i] - bl[i + 2]).toNumber(), sy(bl[i + 1]).toNumber(),
                        sx(bl[i] + bl[i + 2]).toNumber(), sy(bl[i + 1]).toNumber());
                } else {
                    eqDisc(dc, bl[i], bl[i + 1], bl[i + 2], kind == 0 ? EQ_BALL_SW : EQ_LEATHER, false);
                }
            }
        }
        dc.setPenWidth(1);
    }

    //! Segment (ax,ay) -> (bx,by) in figure units with asymmetric half-width
    //! profiles for its left / right normal; optional rounded caps.
    hidden function profile(dc as Graphics.Dc, ax, ay, bx, by, left as Array, right as Array, c as Number,
            caps as Boolean) as Void {
        ink(dc, c);
        if (_style == SKELETAL) {
            dc.setPenWidth(2);
            dc.drawLine(sx(ax).toNumber(), sy(ay).toNumber(), sx(bx).toNumber(), sy(by).toNumber());
            dc.setPenWidth(1);
            if (caps) {
                dc.fillCircle(sx(ax).toNumber(), sy(ay).toNumber(), 2);
            }
            return;
        }
        var dx = bx - ax;
        var dy = by - ay;
        var ln = Math.sqrt(dx * dx + dy * dy);
        if (ln < 0.001) {
            return;
        }
        var nx = -dy / ln;
        var ny = dx / ln;
        var ts = FigureShapes.PROFILE_T;
        var n = ts.size();
        for (var i = 0; i < n; i++) {
            var px = ax + dx * ts[i];
            var py = ay + dy * ts[i];
            setPt(_prof[i], sx(px + nx * left[i]), sy(py + ny * left[i]));
            setPt(_prof[2 * n - 1 - i], sx(px - nx * right[i]), sy(py - ny * right[i]));
        }
        poly(dc, _prof);
        if (caps) {
            cap(dc, ax, ay, nx, ny, left[0], right[0]);
            cap(dc, bx, by, nx, ny, left[n - 1], right[n - 1]);
        }
        // X-ray: muscle fibres along the highlighted segment
        if (_pass == PASS_FILL && c == Theme.GREEN) {
            dc.setColor(X_FIBRE, Graphics.COLOR_TRANSPARENT);
            for (var k = 0; k < 3; k++) {
                var fr = -0.45 + 0.45 * k;    // across the width
                var x0 = 0;
                var y0 = 0;
                for (var i = 1; i < n - 1; i++) {
                    var w = (fr < 0) ? right[i] * fr : left[i] * fr;
                    var qx = sx(ax + dx * ts[i] + nx * w).toNumber();
                    var qy = sy(ay + dy * ts[i] + ny * w).toNumber();
                    if (i > 1) {
                        dc.drawLine(x0, y0, qx, qy);
                    }
                    x0 = qx;
                    y0 = qy;
                }
            }
        }
    }

    //! Round joint: circle spanning both sides of a segment end.
    hidden function cap(dc as Graphics.Dc, x, y, nx, ny, l, r) as Void {
        var off = (l - r) / 2;
        var rad = ((l + r) / 2 * _scale).toNumber();
        circ(dc, sx(x + nx * off).toNumber(), sy(y + ny * off).toNumber(), (rad < 1) ? 1 : rad);
    }

    hidden function leg(dc as Graphics.Dc, kn as Number, an as Number, footAngle,
            pThigh as Number, pShin as Number, pFoot as Number, base as Number) as Void {
        if ((_parts & pThigh) != 0) {
            profile(dc, _j[0], _j[1], _j[2 * kn], _j[2 * kn + 1], FigureShapes.THIGH_L, FigureShapes.THIGH_R,
                color(pThigh, base), true);
        }
        if ((_parts & pShin) != 0) {
            profile(dc, _j[2 * kn], _j[2 * kn + 1], _j[2 * an], _j[2 * an + 1], FigureShapes.SHIN_L, FigureShapes.SHIN_R,
                color(pShin, base), true);
        }
        if ((_parts & pFoot) != 0) {
            foot(dc, an, footAngle, color(pFoot, base));
        }
    }

    //! Shaped foot: outline in the foot frame rotated by the foot angle.
    hidden function foot(dc as Graphics.Dc, an as Number, angle, c as Number) as Void {
        var ax = _j[2 * an];
        var ay = _j[2 * an + 1];
        var fx = Math.cos(angle * Skeleton.DEG);
        var fy = Math.sin(angle * Skeleton.DEG);
        ink(dc, c);
        if (_style == SKELETAL) {
            dc.setPenWidth(2);
            dc.drawLine(sx(ax).toNumber(), sy(ay).toNumber(), sx(ax + Skeleton.FOOT * fx).toNumber(),
                sy(ay + Skeleton.FOOT * fy).toNumber());
            dc.setPenWidth(1);
            return;
        }
        var outline = FigureShapes.FOOT_OUTLINE;
        for (var i = 0; i < outline.size(); i++) {
            var lx = outline[i][0];
            var ly = outline[i][1];
            setPt(_foot[i], sx(ax + lx * fx - ly * fy), sy(ay + lx * fy + ly * fx));
        }
        poly(dc, _foot);
    }

    //! Upper arm, forearm and a palm that continues the forearm by handBend
    //! (e.g. 90 deg = flat on the floor in quadruped, 45 deg = flat on a wall).
    hidden function arm(dc as Graphics.Dc, el as Number, wr as Number, forearmAngle, part as Number,
            base as Number) as Void {
        if ((_parts & part) == 0) {
            return;
        }
        var c = color(part, base);
        var sh = Skeleton.J_SHOULDER;
        profile(dc, _j[2 * sh], _j[2 * sh + 1], _j[2 * el], _j[2 * el + 1], FigureShapes.UARM_L, FigureShapes.UARM_R, c, true);
        profile(dc, _j[2 * el], _j[2 * el + 1], _j[2 * wr], _j[2 * wr + 1], FigureShapes.FARM_L, FigureShapes.FARM_R, c, true);
        var ha = (forearmAngle + _handBend) * Skeleton.DEG;
        var wx = _j[2 * wr];
        var wy = _j[2 * wr + 1];
        profile(dc, wx, wy, wx + FigureShapes.HAND_LEN * Math.cos(ha), wy + FigureShapes.HAND_LEN * Math.sin(ha),
            FigureShapes.HAND_L, FigureShapes.HAND_R, c, false);
    }

    //! Torso along the spine curve (quadratic through the control point):
    //! back profile on the left normal, front profile on the right.
    hidden function torso(dc as Graphics.Dc, c as Number) as Void {
        var hx = _j[2 * Skeleton.J_HIP];
        var hy = _j[2 * Skeleton.J_HIP + 1];
        var shx = _j[2 * Skeleton.J_SHOULDER];
        var shy = _j[2 * Skeleton.J_SHOULDER + 1];
        var qx = 2 * _j[2 * Skeleton.J_SPINE_C] - (hx + shx) / 2;
        var qy = 2 * _j[2 * Skeleton.J_SPINE_C + 1] - (hy + shy) / 2;
        var n = FigureShapes.TORSO_N;
        var back = FigureShapes.TORSO_BACK;
        var front = FigureShapes.TORSO_FRONT;
        ink(dc, c);
        if (_style == SKELETAL) {
            dc.setPenWidth(3);
            var px0 = sx(hx);
            var py0 = sy(hy);
            for (var i = 1; i <= n; i++) {
                var t = i.toFloat() / n;
                var u = 1.0 - t;
                var nx0 = sx(u * u * hx + 2 * u * t * qx + t * t * shx);
                var ny0 = sy(u * u * hy + 2 * u * t * qy + t * t * shy);
                dc.drawLine(px0.toNumber(), py0.toNumber(), nx0.toNumber(), ny0.toNumber());
                px0 = nx0;
                py0 = ny0;
            }
            dc.setPenWidth(1);
            return;
        }
        for (var i = 0; i <= n; i++) {
            var t = i.toFloat() / n;
            var u = 1.0 - t;
            var fx = u * u * hx + 2 * u * t * qx + t * t * shx;
            var fy = u * u * hy + 2 * u * t * qy + t * t * shy;
            var tx = 2 * u * (qx - hx) + 2 * t * (shx - qx);
            var ty = 2 * u * (qy - hy) + 2 * t * (shy - qy);
            var ln = Math.sqrt(tx * tx + ty * ty);
            if (ln < 0.001) {
                ln = 1.0;
            }
            var nx = -ty / ln;          // left normal = back
            var ny = tx / ln;
            setPt(_torso[i], sx(fx + nx * back[i]), sy(fy + ny * back[i]));
            setPt(_torso[2 * (n + 1) - 1 - i], sx(fx - nx * front[i]), sy(fy - ny * front[i]));
        }
        poly(dc, _torso);
        var r0 = ((back[0] + front[0]) / 2 * _scale).toNumber();
        var r1 = ((back[n] + front[n]) / 2 * _scale).toNumber();
        circ(dc, sx(hx).toNumber(), sy(hy).toNumber(), r0);
        circ(dc, sx(shx).toNumber(), sy(shy).toNumber(), r1);
        // X-ray anatomy hint: spine line inside the back
        if (_pass == PASS_FILL) {
            dc.setColor((c == Theme.GREEN) ? X_FIBRE : X_HINT, Graphics.COLOR_TRANSPARENT);
            var x0 = 0;
            var y0 = 0;
            for (var i = 0; i <= n; i++) {
                var t = i.toFloat() / n;
                var u = 1.0 - t;
                var fx = u * u * hx + 2 * u * t * qx + t * t * shx;
                var fy = u * u * hy + 2 * u * t * qy + t * t * shy;
                var tx = 2 * u * (qx - hx) + 2 * t * (shx - qx);
                var ty = 2 * u * (qy - hy) + 2 * t * (shy - qy);
                var ln = Math.sqrt(tx * tx + ty * ty);
                if (ln < 0.001) {
                    ln = 1.0;
                }
                var w = back[i] * 0.55;
                var px2 = sx(fx - ty / ln * w).toNumber();
                var py2 = sy(fy + tx / ln * w).toNumber();
                if (i > 0) {
                    dc.drawLine(x0, y0, px2, py2);
                }
                x0 = px2;
                y0 = py2;
            }
        }
    }

    //! Neck, skull and jaw. The jaw sits on the face side (right normal of the
    //! neck direction), so the figure visibly looks where it faces.
    hidden function head(dc as Graphics.Dc, headAngle, c as Number) as Void {
        var hx = Math.cos(headAngle * Skeleton.DEG);
        var hy = Math.sin(headAngle * Skeleton.DEG);
        var sxp = _j[2 * Skeleton.J_SHOULDER];
        var syp = _j[2 * Skeleton.J_SHOULDER + 1];
        var reach = Skeleton.NECK + NECK_EXTRA;
        profile(dc, sxp, syp, sxp + reach * hx, syp + reach * hy, FigureShapes.NECK_L, FigureShapes.NECK_R, c, false);
        var cx = _j[2 * Skeleton.J_HEAD];
        var cy = _j[2 * Skeleton.J_HEAD + 1];
        ink(dc, c);
        if (_style == SKELETAL) {
            dc.fillCircle(sx(cx).toNumber(), sy(cy).toNumber(), (FigureShapes.HEAD_DRAW_R * _scale * 0.8).toNumber());
            return;
        }
        circ(dc, sx(cx).toNumber(), sy(cy).toNumber(), (FigureShapes.HEAD_DRAW_R * _scale).toNumber());
        var jx0 = cx + hy * 2.2 - hx * 2.6;    // face = (hy, -hx)
        var jy0 = cy - hx * 2.2 - hy * 2.6;
        circ(dc, sx(jx0).toNumber(), sy(jy0).toNumber(), (FigureShapes.JAW_R * _scale).toNumber());
    }

    //! Movement range: thin arc around a joint between two angles.
    hidden function drawRange(dc as Graphics.Dc, def) as Void {
        var range = def[:range];
        if (range == null) {
            return;
        }
        var j = def[:rangeJoint];
        var a0 = range[1];
        var a1 = range[2];
        if (_mirror) {
            var t = 180 - a1;
            a1 = 180 - a0;
            a0 = t;
        }
        dc.setColor(Theme.TRACK, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(2);
        dc.drawArc(jx(j).toNumber(), jy(j).toNumber(), (range[0] * _scale).toNumber(), Graphics.ARC_COUNTER_CLOCKWISE,
            Hud.deg(a0), Hud.deg(a1));
        dc.setPenWidth(1);
    }

    //! Direction arrows bound to the active segment, or ON_HOLD once held.
    hidden function drawArrows(dc as Graphics.Dc, def, sampler as PoseSampler) as Void {
        var arrows = def[:arrows];
        if (arrows == null) {
            return;
        }
        dc.setColor((_xray && _style != SKELETAL && !_natural) ? X_RED : Theme.GREEN, Graphics.COLOR_TRANSPARENT);
        for (var i = 0; i < arrows.size(); i++) {
            var ar = arrows[i];
            var bind = ar[ar.size() - 1];
            var show = (bind == ON_HOLD) ? sampler.holding : (bind == sampler.segment && !sampler.holding);
            if (!show) {
                continue;
            }
            dc.setPenWidth(2);
            if (ar[0] == ARROW_LINE) {
                var ax = sx(ar[1]);
                var ay = sy(ar[2]);
                var bx = sx(ar[3]);
                var by = sy(ar[4]);
                dc.drawLine(ax.toNumber(), ay.toNumber(), bx.toNumber(), by.toNumber());
                var dx = bx - ax;
                var dy = by - ay;
                var ln = Math.sqrt(dx * dx + dy * dy);
                if (ln > 0.001) {
                    arrowHead(dc, bx, by, dx / ln, dy / ln);
                }
            } else {
                var ccx = sx(ar[1]);
                var ccy = sy(ar[2]);
                var r = ar[3] * _scale;
                var a0 = ar[4];
                var a1 = ar[5];
                if (_mirror) {
                    a0 = 180 - a0;
                    a1 = 180 - a1;
                }
                var ccw = a1 > a0;
                dc.drawArc(ccx.toNumber(), ccy.toNumber(), r.toNumber(),
                    ccw ? Graphics.ARC_COUNTER_CLOCKWISE : Graphics.ARC_CLOCKWISE, Hud.deg(a0), Hud.deg(a1));
                // tip at a1; screen tangent of travel: CCW (-sin, -cos), CW (sin, cos)
                var rad = a1 * Skeleton.DEG;
                var s = ccw ? -1.0 : 1.0;
                arrowHead(dc, ccx + r * Math.cos(rad), ccy - r * Math.sin(rad), s * Math.sin(rad), s * Math.cos(rad));
            }
            dc.setPenWidth(1);
        }
    }

    //! Filled arrow head at (x, y) pointing along unit (dx, dy).
    hidden function arrowHead(dc as Graphics.Dc, x, y, dx, dy) as Void {
        var s = 5.0 * _px;
        var bx = x - dx * s;
        var by = y - dy * s;
        setPt(_tri[0], x, y);
        setPt(_tri[1], bx - dy * s * 0.6, by + dx * s * 0.6);
        setPt(_tri[2], bx + dy * s * 0.6, by - dx * s * 0.6);
        dc.fillPolygon(_tri);
    }
}
