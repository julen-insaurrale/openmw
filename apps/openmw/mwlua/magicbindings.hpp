#ifndef MWLUA_MAGICBINDINGS_H
#define MWLUA_MAGICBINDINGS_H

#include <sol/forward.hpp>

namespace ESM
{
    struct Spell;
}

namespace MWLua
{
    struct Context;
    class Object;
    struct SelfObject;

    sol::table initCoreMagicBindings(const Context& context);
    void addActorMagicBindings(sol::table& actor, const Context& context);

    // Shared by the spell specific functions and get/setSelectedCastable
    sol::optional<const ESM::Spell*> getSelectedSpell(const Object& actor);
    void setSelectedSpell(const Context& context, const SelfObject& actor, const sol::object& spellOrId);
}

#endif // MWLUA_MAGICBINDINGS_H
