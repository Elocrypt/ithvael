// Ithvael: Sanity: Renewed rules for vampire players (Vampirism).
//
// Darkness is home for a vampire, so Sanity's darkness drain is cancelled for them.
// In exchange vampires get two drains of their own:
//   - Sun dread: losing sanity while taking sun damage.
//   - The Thirst: losing sanity while their blood bar is low.
//     (Sanity's hunger drain is off for everyone, and vampires live on blood, not food.)
//
// Drain values use the same units as config/sanity_renewed/default.toml:
// % of the sanity bar per second, negative = losing sanity.
// Server-side; checks each player once per second.

const VAMPIRE_SANITY = {
  cancelDarknessDrain: true,
  sunDrain: -0.3,          // darkness is -0.15, so the sun is twice as bad
  thirstDrain: -0.25,
  thirstBloodLevel: 6      // blood bar is 0-20; drains at or below this
}

const $SanityHolder = Java.loadClass('guivnf.sanity_renewed.capability.SanityHolder')
const $SanityProcessor = Java.loadClass('guivnf.sanity_renewed.SanityProcessor')
const $SanityConfig = Java.loadClass('guivnf.sanity_renewed.config.ConfigProxy')
const $VampirismHelper = Java.loadClass('de.teamlapen.vampirism.util.Helper')
const $VampirePlayer = Java.loadClass('de.teamlapen.vampirism.entity.player.vampire.VampirePlayer')
const $BlockPos = Java.loadClass('net.minecraft.core.BlockPos')

const VAMPIRE_SANITY_INTERVAL = 20 // ticks

// Sanity Renewed keeps sanity as 0..1 (1 = fully insane) and applies passive sources
// every tick as -(config value) / 2000, scaled by its positive/negative multipliers.
function vampireSanityPerTick(player, percentPerSecond) {
  const perTick = -percentPerSecond / 2000
  return perTick * $SanityProcessor.getSanityMultiplier(player, perTick)
}

PlayerEvents.tick(event => {
  const player = event.player
  if (player.tickCount % VAMPIRE_SANITY_INTERVAL !== 0) return
  if (player.isCreative() || player.isSpectator()) return
  if (!$VampirismHelper.isVampire(player)) return

  const sanity = $SanityHolder.get(player)
  if (sanity == null) return

  const level = player.level()
  let change = 0

  if (VAMPIRE_SANITY.cancelDarknessDrain) {
    const dim = level.dimension().location()
    const light = level.getMaxLocalRawBrightness($BlockPos.containing(player.getEyePosition()))
    const darkness = $SanityConfig.getDarkness(dim)
    if (darkness > 0 && light <= $SanityConfig.getDarknessThreshold(dim)) {
      // Give back exactly what Sanity Renewed took this tick
      change -= darkness * $SanityProcessor.getSanityMultiplier(player, darkness)
    }
  }

  const vampire = $VampirePlayer.get(player)
  if (vampire.isGettingSundamage(level, false)) {
    change += vampireSanityPerTick(player, VAMPIRE_SANITY.sunDrain)
  }
  if (vampire.getBloodLevel() <= VAMPIRE_SANITY.thirstBloodLevel) {
    change += vampireSanityPerTick(player, VAMPIRE_SANITY.thirstDrain)
  }

  if (change !== 0) {
    sanity.setSanity(sanity.getSanity() + change * VAMPIRE_SANITY_INTERVAL)
  }
})
