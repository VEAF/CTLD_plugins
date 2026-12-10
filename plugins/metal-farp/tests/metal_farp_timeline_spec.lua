---@diagnostic disable
-- plugins/metal-farp/tests/metal_farp_timeline_spec.lua
-- Freezes the choreography of the construction animation (issue #27): which object appears when.
-- A change to a delay must be made here too, and in the timeline of the scene header and RECIPE.md.
-- ============================================================

local ROOT = debug.getinfo(1, "S").source:match("^@(.+)plugins[\\/]") or ""

describe("metal-farp timeline", function()

    setup(function()
        dofile(ROOT .. "plugins/metal-farp/src/CTLD_metalFarpScene.lua")
    end)

    it("plays each step at its documented time", function()
        local steps = CTLDSceneManager.getInstance():getModel("Metal FARP").steps
        -- As CtldScene schedules them: step 1 after its own delay, then step N+1 after the delay of step N.
        local time, played = steps[1].delayAfterPreviousStep, {}
        for i, step in ipairs(steps) do
            played[i] = { step.registryKey or "(action)", time }
            time = time + step.delayAfterPreviousStep
        end
        assert.same({
            { "Fuel_Truck", 0 },
            { "repare_Truck", 0 },
            { "FARP_Tent", 0 },
            { "Tower Crane", 0.5 },
            { "FG_small_Helipad_Under_Construction", 5.5 },
            { "(action)", 25.5 },               -- construction pad removed
            { "FG_small_Helipad", 25.5 },
            { "(action)", 30.5 },               -- crane removed
            { "ammo_cargo", 30.5 },
            { "NF-2_LightOn", 30.5 },
            { "Windsock", 35 },
            { "us carrier shooter", 35 },
            { "(action)", 35 },                 -- warehouse stocked, "Complete!"
        }, played)
    end)

end)
