// Ithvael: Sanity: Renewed rules for vampire players (Vampirism).
//
// Darkness is home for a vampire, so Sanity's darkness drain does not apply to them.
// In exchange vampires get two drains of their own:
//   - Sun dread: losing sanity while taking sun damage.
//   - The Thirst: losing sanity while their blood bar is low.
//     (Sanity's hunger drain is off for everyone, and vampires live on blood, not food.)
//
// How: Sanity Renewed keeps its passive drains in SanityProcessor.PASSIVE_SANITY_SOURCES.
// We swap its Darkness entry for one that checks for vampires first. Because the change
// happens inside Sanity's own calculation, its HUD arrow and "losing sanity" overlay
// show the real state. If the swap ever fails, a fallback corrects sanity once a second
// instead (the numbers stay right, but the overlay may show a drain that isn't happening).
//
// Drain values use the same units as config/sanity_renewed/default.toml:
// % of the sanity bar per second, negative = losing sanity.

const VAMPIRE_SANITY = {
  sunDrain: -0.3,          // darkness is -0.15, so the sun is twice as bad
  thirstDrain: -0.25,
  thirstBloodLevel: 6      // blood bar is 0-20; drains at or below this
}

const $SanityHolder = Java.loadClass('guivnf.sanity_renewed.capability.SanityHolder')
const $SanityProcessor = Java.loadClass('guivnf.sanity_renewed.SanityProcessor')
const $SanityConfig = Java.loadClass('guivnf.sanity_renewed.config.ConfigProxy')
const $SanityDarkness = Java.loadClass('guivnf.sanity_renewed.passive.Darkness')
const $PassiveSanitySource = Java.loadClass('guivnf.sanity_renewed.passive.IPassiveSanitySource')
const $VampirismHelper = Java.loadClass('de.teamlapen.vampirism.util.Helper')
const $VampirePlayer = Java.loadClass('de.teamlapen.vampirism.entity.player.vampire.VampirePlayer')
const $BlockPos = Java.loadClass('net.minecraft.core.BlockPos')

// Sanity's passive sources return a per-tick amount where positive = towards insanity:
// -(config value) / 2000. Sanity applies its own multipliers afterwards.
function vampireSanityInternal(percentPerSecond) {
  return -percentPerSecond / 2000
}

// KubeJS exposes some Java methods as properties (player.level, level.dimension).
function vampireSanityGet(obj, name) {
  const v = obj[name]
  return typeof v === 'function' ? obj[name]() : v
}

// Sun dread + the Thirst for one vampire, as a per-tick Sanity amount
function vampireOwnDrain(player) {
  const vampire = $VampirePlayer.get(player)
  let drain = 0
  if (vampire.isGettingSundamage(vampireSanityGet(player, 'level'), false)) {
    drain += vampireSanityInternal(VAMPIRE_SANITY.sunDrain)
  }
  if (vampire.getBloodLevel() <= VAMPIRE_SANITY.thirstBloodLevel) {
    drain += vampireSanityInternal(VAMPIRE_SANITY.thirstDrain)
  }
  return drain
}

// ---- Main method: replace Sanity's Darkness source ----------------------------------

function vampireSanityInstallSource() {
  const sources = $SanityProcessor.PASSIVE_SANITY_SOURCES

  // Find the Darkness slot. On server start it holds Sanity's own Darkness source.
  // After /reload it holds our replacement from the previous load, which sits where
  // Darkness was: slot 6 of 15 in Sanity Renewed 21.1.4.
  const DARKNESS_SLOT_AFTER_RELOAD = 6
  let slot = -1
  for (let i = 0; i < sources.size(); i++) {
    if (sources.get(i) instanceof $SanityDarkness) {
      slot = i
      break
    }
  }
  if (slot < 0 && sources.size() === 15) slot = DARKNESS_SLOT_AFTER_RELOAD
  if (slot < 0) return false

  // A fresh copy of Sanity's own darkness check, for everyone who isn't a vampire
  const original = new $SanityDarkness()
  let errorLogged = false

  sources[slot] = (player, sanity, dim) => {
    try {
      if ($VampirismHelper.isVampire(player)) return vampireOwnDrain(player)
    } catch (e) {
      if (!errorLogged) {
        errorLogged = true
        console.error('vampire_sanity.js: vampire check failed, using normal darkness (logged once): ' + e)
      }
    }
    return original.get(player, sanity, dim)
  }

  // Make sure the list now holds a real Sanity source; otherwise put the original back
  if (!(sources.get(slot) instanceof $PassiveSanitySource)) {
    sources.set(slot, original)
    return false
  }
  return true
}

let vampireSanityUsingSource = false
try {
  vampireSanityUsingSource = vampireSanityInstallSource()
} catch (e) {
  console.error('vampire_sanity.js: could not replace the Darkness source: ' + e)
}
if (vampireSanityUsingSource) {
  console.info('vampire_sanity.js: vampire sanity rules active (Darkness source replaced)')
} else {
  console.warn('vampire_sanity.js: using the once-a-second fallback')
}

// ---- Fallback: correct sanity once a second ------------------------------------------

function vampireSanityFallbackTick(player) {
  if (player.tickCount % 20 !== 0) return
  if (player.isCreative() || player.isSpectator()) return
  if (!$VampirismHelper.isVampire(player)) return
  const sanity = $SanityHolder.get(player)
  if (sanity == null) return

  const level = vampireSanityGet(player, 'level')
  const key = vampireSanityGet(level, 'dimension')
  const dim = typeof key.location === 'function' ? key.location() : key
  let change = vampireOwnDrain(player) * $SanityProcessor.getSanityMultiplier(player, 1)

  const light = level.getMaxLocalRawBrightness($BlockPos.containing(player.getEyePosition()))
  const darkness = $SanityConfig.getDarkness(dim)
  if (darkness > 0 && light <= $SanityConfig.getDarknessThreshold(dim)) {
    change -= darkness * $SanityProcessor.getSanityMultiplier(player, darkness)
  }
  if (change !== 0) sanity.setSanity(sanity.getSanity() + change * 20)
}

let vampireSanityFallbackErrorLogged = false
PlayerEvents.tick(event => {
  if (vampireSanityUsingSource) return
  try {
    vampireSanityFallbackTick(event.player)
  } catch (e) {
    if (!vampireSanityFallbackErrorLogged) {
      vampireSanityFallbackErrorLogged = true
      console.error('vampire_sanity.js fallback stopped working (logged once): ' + e)
    }
  }
})
