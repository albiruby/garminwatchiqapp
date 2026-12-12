import Toybox.Attention;
import Toybox.Lang;
import Toybox.Math;

class BattleEngine {
    const STAGE_MULTS as Array<Number> = [67, 80, 100, 125, 150];

    var playerDex as Number = 1;
    var enemyDex as Number = 4;
    var pMaxHp as Number = 50;
    var eMaxHp as Number = 50;
    var pHp as Number = 50;
    var eHp as Number = 50;
    var pAtkStg as Number = 2;
    var pDefStg as Number = 2;
    var pSpdStg as Number = 2;
    var eAtkStg as Number = 2;
    var eDefStg as Number = 2;
    var eSpdStg as Number = 2;
    var pStatus as Number = 0;
    var eStatus as Number = 0;
    var pShield as Boolean = false;
    var eShield as Boolean = false;
    var pHealsLeft as Number = 2;
    var eHealsLeft as Number = 2;
    var turns as Number = 0;
    var finished as Boolean = false;
    var playerWon as Boolean = false;
    var rewardCoins as Number = 0;
    var lastLog as String = "PICK A MOVE!";
    var lastDmg as Number = 0;
    var lastMoveElem as Number = 0;
    var lastHitEnemy as Boolean = true;

    function initialize(pDex as Number, eDex as Number) { startMatch(pDex, eDex); }

    function startMatch(pDex as Number, eDex as Number) as Void {
        playerDex = pDex;
        enemyDex = eDex;
        pMaxHp = DinoData.getStat(pDex, 0) + 18;
        eMaxHp = DinoData.getStat(eDex, 0) + 18;
        pHp = pMaxHp; eHp = eMaxHp;
        pAtkStg = 2; pDefStg = 2; pSpdStg = 2;
        eAtkStg = 2; eDefStg = 2; eSpdStg = 2;
        pStatus = 0; eStatus = 0;
        pShield = false; eShield = false;
        pHealsLeft = 2; eHealsLeft = 2;
        turns = 0; finished = false; playerWon = false; rewardCoins = 0;
        lastLog = "VS " + DinoData.getName(eDex) + "!";
    }

    static function pickRandomEnemy(playerDex as Number) as Number {
        var stage = DinoData.getStage(playerDex);
        var pLine = DinoData.getLineId(playerDex);
        var eLine = (Math.rand() % DinoData.TOTAL_LINES) + 1;
        if (eLine == pLine) { eLine = (eLine % DinoData.TOTAL_LINES) + 1; }
        return DinoData.getDexId(eLine, stage);
    }

    function executeTurn(playerMoveSlot as Number) as Void {
        if (finished) { return; }
        turns++;
        var pMoveId = DinoData.getStat(playerDex, 5 + playerMoveSlot);
        var eMoveSlot = chooseAiMoveSlot();
        var eMoveId = DinoData.getStat(enemyDex, 5 + eMoveSlot);

        var pSpd = (DinoData.getStat(playerDex, 3) * STAGE_MULTS[pSpdStg]) / 100;
        var eSpd = (DinoData.getStat(enemyDex, 3) * STAGE_MULTS[eSpdStg]) / 100;
        if (pSpd >= eSpd) {
            runAction(true, pMoveId);
            if (!finished) { runAction(false, eMoveId); }
        } else {
            runAction(false, eMoveId);
            if (!finished) { runAction(true, pMoveId); }
        }
        if (!finished) { applyEndTurnStatus(); }
    }

    function chooseAiMoveSlot() as Number {
        var bestSlot = 0;
        var bestScore = -1;
        for (var i = 0; i < 4; i++) {
            var mId = DinoData.getStat(enemyDex, 5 + i);
            var pwr = DinoData.getMoveField(mId, 1);
            var eff = DinoData.getMoveField(mId, 3);
            var score = 10;
            if (pwr > 0) {
                var est = estimateDamage(false, mId, false);
                score = est * 2;
                if (est >= pHp) { score += 500; }
            } else if (eff == DinoData.EFF_HEAL && eHp < (eMaxHp * 40) / 100 && eHealsLeft > 0) {
                score = 120;
            } else if (eff == DinoData.EFF_SHIELD && !eShield) {
                score = 45;
            } else {
                score = 35;
            }
            score += (Math.rand() % 12);
            if (score > bestScore) { bestScore = score; bestSlot = i; }
        }
        return bestSlot;
    }

    function estimateDamage(isPlayer as Boolean, moveId as Number, withRandom as Boolean) as Number {
        var atkDex = isPlayer ? playerDex : enemyDex;
        var defDex = isPlayer ? enemyDex : playerDex;
        var pwr = DinoData.getMoveField(moveId, 1);
        if (pwr <= 0) { return 0; }

        var atkElem = DinoData.getStat(atkDex, 4);
        var defElem = DinoData.getStat(defDex, 4);
        var moveElem = DinoData.getMoveField(moveId, 0);

        var effAtk = (DinoData.getStat(atkDex, 1) * STAGE_MULTS[isPlayer ? pAtkStg : eAtkStg]) / 100;
        var effDef = (DinoData.getStat(defDex, 2) * STAGE_MULTS[isPlayer ? eDefStg : pDefStg]) / 100;
        if ((isPlayer ? pStatus : eStatus) == DinoData.EFF_BURN) { effAtk = (effAtk * 80) / 100; }
        if (effDef < 10) { effDef = 10; }

        var raw = (pwr * effAtk) / effDef;
        var stab = (moveElem == atkElem) ? 120 : 100;
        var tMult = DinoData.getTypeMult(moveElem, defElem);
        var randPct = withRandom ? (90 + (Math.rand() % 16)) : 100;
        var crit = (withRandom && (Math.rand() % 16 == 0)) ? 150 : 100;

        var dmg = (raw * stab * tMult) / 10000;
        dmg = (dmg * crit * randPct) / 10000;
        if (isPlayer ? eShield : pShield) { dmg = (dmg * 60) / 100; }
        return (dmg < 1) ? 1 : dmg;
    }

    function runAction(isPlayer as Boolean, moveId as Number) as Void {
        var status = isPlayer ? pStatus : eStatus;
        if (status == DinoData.EFF_STUN && (Math.rand() % 100 < 35)) {
            if (isPlayer) { pStatus = 0; } else { eStatus = 0; }
            lastLog = (isPlayer ? "YOU" : "FOE") + " STUNNED!";
            return;
        }
        var acc = DinoData.getMoveField(moveId, 2);
        if ((Math.rand() % 100) >= acc) {
            lastLog = DinoData.getMoveName(moveId) + " MISSED!";
            return;
        }
        var pwr = DinoData.getMoveField(moveId, 1);
        var eff = DinoData.getMoveField(moveId, 3);
        var ch  = DinoData.getMoveField(moveId, 4);

        if (pwr > 0) {
            var dmg = estimateDamage(isPlayer, moveId, true);
            lastDmg = dmg;
            lastMoveElem = DinoData.getMoveField(moveId, 0);
            lastHitEnemy = isPlayer;
            var tMult = DinoData.getTypeMult(
                DinoData.getMoveField(moveId, 0),
                DinoData.getStat(isPlayer ? enemyDex : playerDex, 4)
            );
            if (isPlayer) {
                eShield = false; eHp -= dmg; if (eHp < 0) { eHp = 0; }
            } else {
                pShield = false; pHp -= dmg; if (pHp < 0) { pHp = 0; }
            }
            vibrateHit(tMult >= 150);
            if (tMult >= 150) { lastLog = "SUPER! -" + dmg + " HP"; }
            else if (tMult < 100) { lastLog = "WEAK! -" + dmg + " HP"; }
            else { lastLog = DinoData.getMoveName(moveId) + " -" + dmg; }
            if (eff > 0 && (Math.rand() % 100 < ch)) { applyEffect(isPlayer, eff); }
        } else {
            applyEffect(isPlayer, eff);
        }

        if (eHp <= 0 || pHp <= 0) {
            finished = true;
            playerWon = (eHp <= 0);
            rewardCoins = SaveStore.recordBattle(playerDex, enemyDex, playerWon);
        }
    }

    function applyEffect(isPlayer as Boolean, eff as Number) as Void {
        if (eff == DinoData.EFF_HEAL) {
            if (isPlayer && pHealsLeft > 0) {
                pHealsLeft--; pHp += (pMaxHp * 30) / 100; if (pHp > pMaxHp) { pHp = pMaxHp; }
                lastLog = "HEALED HP!";
            } else if (!isPlayer && eHealsLeft > 0) {
                eHealsLeft--; eHp += (eMaxHp * 30) / 100; if (eHp > eMaxHp) { eHp = eMaxHp; }
                lastLog = "FOE HEALED!";
            }
        } else if (eff == DinoData.EFF_SHIELD) {
            if (isPlayer) { pShield = true; } else { eShield = true; }
            lastLog = "SHIELD UP!";
        } else if (eff == DinoData.EFF_ATK_UP) {
            if (isPlayer && pAtkStg < 4) { pAtkStg++; }
            if (!isPlayer && eAtkStg < 4) { eAtkStg++; }
            lastLog = "ATK UP!";
        } else if (eff == DinoData.EFF_DEF_UP) {
            if (isPlayer && pDefStg < 4) { pDefStg++; }
            if (!isPlayer && eDefStg < 4) { eDefStg++; }
            lastLog = "DEF UP!";
        } else if (eff == DinoData.EFF_SPD_UP) {
            if (isPlayer && pSpdStg < 4) { pSpdStg++; }
            if (!isPlayer && eSpdStg < 4) { eSpdStg++; }
            lastLog = "SPD UP!";
        } else if (eff == DinoData.EFF_ATK_DN) {
            if (isPlayer && eAtkStg > 0) { eAtkStg--; }
            if (!isPlayer && pAtkStg > 0) { pAtkStg--; }
        } else if (eff == DinoData.EFF_DEF_DN) {
            if (isPlayer && eDefStg > 0) { eDefStg--; }
            if (!isPlayer && pDefStg > 0) { pDefStg--; }
        } else if (eff == DinoData.EFF_BURN || eff == DinoData.EFF_POISON || eff == DinoData.EFF_STUN) {
            if (isPlayer && eStatus == 0) { eStatus = eff; }
            if (!isPlayer && pStatus == 0) { pStatus = eff; }
        }
    }

    function applyEndTurnStatus() as Void {
        if (pStatus == DinoData.EFF_BURN) { pHp -= (pMaxHp / 10); }
        else if (pStatus == DinoData.EFF_POISON) { pHp -= (pMaxHp / 8); }
        if (eStatus == DinoData.EFF_BURN) { eHp -= (eMaxHp / 10); }
        else if (eStatus == DinoData.EFF_POISON) { eHp -= (eMaxHp / 8); }
        if (pHp < 0) { pHp = 0; }
        if (eHp < 0) { eHp = 0; }
        if (eHp <= 0 || pHp <= 0) {
            finished = true;
            playerWon = (eHp <= 0);
            rewardCoins = SaveStore.recordBattle(playerDex, enemyDex, playerWon);
        }
    }

    function vibrateHit(strong as Boolean) as Void {
        if (Attention has :vibrate) {
            var profile = [new Attention.VibeProfile(strong ? 90 : 45, strong ? 90 : 40)];
            Attention.vibrate(profile);
        }
    }
}
