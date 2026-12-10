---@diagnostic disable
-- plugins/metal-farp/tests/metal_farp_missing_mod_spec.lua
-- Without the FG_small_Helipad mod the scene must stop before it deploys anything and say why
-- (issue #26). DCS still returns an object for an unknown "Heliports" type, so only the
-- construction pad (a "Fortifications" type, refused by DCS) can tell the mod is missing.
-- ============================================================

local ROOT = debug.getinfo(1, "S").source:match("^@(.+)plugins[\\/]") or ""

describe("metal-farp without its mod", function()

    local realSpawn, realOutText, probe, probeDestroyed, modInstalled, spawnedKeys, messages, aborted
    local menuRefreshed

    local function runFirstStepGuard()
        local scene = { _refX = 0, _refZ = 0, _refHdgRad = 0, _coalitionId = 2, _countryId = 2,
                        _params = {}, abort = function() aborted = true end,
                        _onComplete = function() menuRefreshed = true end }
        local step = CTLDSceneManager.getInstance():getModel("Metal FARP").steps[1]
        assert.is_function(step.preFunc, "the first step must check the mod before it spawns anything")
        step.preFunc({ scene = scene, step = step })
    end

    setup(function()
        dofile(ROOT .. "plugins/metal-farp/src/CTLD_metalFarpScene.lua")
        realSpawn = CTLDObjectRegistry.spawnObject
        _G.CTLDObjectRegistry.spawnObject = function(key)
            spawnedKeys[#spawnedKeys + 1] = key
            if modInstalled then return probe end
        end
        realOutText = trigger.action.outText
        _G.trigger.action.outText = function(text) messages[#messages + 1] = text end
    end)

    teardown(function()
        _G.CTLDObjectRegistry.spawnObject = realSpawn
        _G.trigger.action.outText = realOutText
    end)

    before_each(function()
        probeDestroyed, aborted, spawnedKeys, messages, menuRefreshed = false, false, {}, {}, false
        probe = { destroy = function() probeDestroyed = true end }
    end)

    it("stops the scene and tells the players when the mod is missing", function()
        modInstalled = false
        runFirstStepGuard()
        assert.is_true(aborted)
        assert.equals(1, #messages)
        assert.truthy(messages[1]:find("FG_small_Helipad", 1, true))
    end)

    -- An aborted scene never completes, so nothing else would show the "Pack" entry the message points to.
    it("refreshes the menu so the crate can be packed back at once", function()
        modInstalled = false
        runFirstStepGuard()
        assert.is_true(menuRefreshed)
    end)

    it("checks with the construction pad and removes it at once when the mod is there", function()
        modInstalled = true
        runFirstStepGuard()
        assert.same({ "FG_small_Helipad_Under_Construction" }, spawnedKeys)
        assert.is_true(probeDestroyed)
        assert.is_false(aborted)
        assert.equals(0, #messages)
        assert.is_false(menuRefreshed)
    end)

end)
