local testing = require('testing_util')
local self = require('openmw.self')
local core = require('openmw.core')
local types = require('openmw.types')

local Actor = types.Actor

local function select(castable)
    Actor.setSelectedCastable(self, castable)
    coroutine.yield()
end

local function expectError(castable, msg)
    local before = Actor.getSelectedCastable(self).id
    local ok, err = pcall(Actor.setSelectedCastable, self, castable)
    testing.expectEqual(ok, false, msg)
    testing.expect(string.find(err, msg, 1, true) ~= nil, 'Unexpected error: ' .. tostring(err))
    coroutine.yield()
    testing.expectEqual(Actor.getSelectedCastable(self).id, before, 'A failed call should not change the selection')
end

testing.registerLocalTestStep('selected castable',
    function(arg)
        local spell = core.magic.spells.records[arg.spellId]
        local ability = core.magic.spells.records[arg.abilityId]
        local inventory = Actor.inventory(self)
        local scroll = inventory:find(arg.scrollId)
        local constantRing = inventory:find(arg.constantRingId)
        local dagger = inventory:find('basic_dagger1h')
        Actor.spells(self):add(spell)
        Actor.spells(self):add(ability)
        select(nil)
        testing.expectEqual(Actor.getSelectedCastable(self), nil)

        select(spell)
        testing.expectEqual(Actor.getSelectedCastable(self).id, spell.id)
        testing.expectNotEqual(core.magic.spells.records[Actor.getSelectedCastable(self).id], nil)
        testing.expectEqual(Actor.getSelectedSpell(self).id, spell.id)
        testing.expectEqual(Actor.getSelectedEnchantedItem(self), nil)

        select(scroll)
        testing.expectEqual(Actor.getSelectedCastable(self), scroll)
        testing.expectEqual(core.magic.spells.records[Actor.getSelectedCastable(self).id], nil)
        testing.expectEqual(Actor.getSelectedSpell(self), nil)
        testing.expectEqual(Actor.getSelectedEnchantedItem(self), scroll)

        select(spell)
        testing.expectEqual(Actor.getSelectedCastable(self).id, spell.id)
        testing.expectEqual(Actor.getSelectedEnchantedItem(self), nil)

        expectError(ability, 'Ability or disease can not be casted')
        expectError(spell.id, 'Spell record, enchanted item or nil expected')
        expectError(scroll.recordId, 'Spell record, enchanted item or nil expected')
        expectError(dagger, 'Item has no castable enchantment')
        expectError(constantRing, 'Item has no castable enchantment')

        select(nil)
        testing.expectEqual(Actor.getSelectedCastable(self), nil)

        -- The older functions still work, and the combined getter sees what they select
        Actor.setSelectedSpell(self, spell.id)
        coroutine.yield()
        testing.expectEqual(Actor.getSelectedCastable(self).id, spell.id)
        Actor.clearSelectedCastable(self)
        coroutine.yield()
        testing.expectEqual(Actor.getSelectedCastable(self), nil)
        Actor.setSelectedEnchantedItem(self, scroll.recordId)
        coroutine.yield()
        testing.expectEqual(Actor.getSelectedCastable(self), scroll)
        Actor.setSelectedSpell(self, nil)
        coroutine.yield()
        testing.expectEqual(Actor.getSelectedCastable(self), nil)

        -- NPCs can't equip an item this way yet (#9501)
        if arg.isPlayer then
            local ring = inventory:find(arg.ringId)
            select(ring)
            testing.expectEqual(Actor.getSelectedCastable(self), ring)
            testing.expect(Actor.hasEquipped(self, ring), 'The selected ring should be equipped')
            select(nil)
        end
    end)

return {
    engineHandlers = {
        onUpdate = testing.updateLocal,
    },
    eventHandlers = testing.localEventHandlers,
}
