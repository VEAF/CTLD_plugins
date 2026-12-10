---@diagnostic disable
-- plugins/metal-farp/tests/metal_farp_pack_spec.lua
-- A packed Metal FARP leaves a DCS airbase behind (a destroyed heliport stays in the world):
-- that leftover must hold nothing, or its fuel exists twice (issue #28).
-- ============================================================

local ROOT = debug.getinfo(1, "S").source:match("^@(.+)plugins[\\/]") or ""

describe("metal-farp packing", function()

    local realAirbase, liquids, weapons, scene, manager

    local warehouse = {
        getLiquidAmount = function(_, t) return liquids[t] end,
        setLiquidAmount = function(_, t, v) liquids[t] = v end,
        getInventory    = function() return { weapon = weapons } end,
        setItem         = function(_, name, count) weapons[name] = count end,
    }

    setup(function()
        dofile(ROOT .. "plugins/metal-farp/src/CTLD_metalFarpScene.lua")
        manager = CTLDSceneManager.getInstance()
        -- Through _G: the plugin runs outside this file's sandbox. The stubs define no Airbase.
        realAirbase = _G.Airbase
        _G.Airbase = { getByName = function(name)
            if name == "FARP_Helipad-1" then
                return { getWarehouse = function() return warehouse end }
            end
        end }
    end)

    teardown(function() _G.Airbase = realAirbase end)

    before_each(function()
        liquids = { [0] = 9000, [1] = 8000, [2] = 7000, [3] = 6000 }
        weapons = { ["weapons.bombs.Mk_82"] = 4 }
        scene = { _modelName = "Metal FARP", _name = "Metal FARP#1", _completed = true,
                  _params = {}, _spawnedObjs = {} }
        -- Run the helipad step as the scene engine does once the pad is spawned.
        for _, step in ipairs(manager:getModel("Metal FARP").steps) do
            if step.registryKey == "FG_small_Helipad" then
                step.func({ scene = scene,
                            spawnedObj = { getName = function() return "FARP_Helipad-1" end } })
            end
        end
    end)

    it("empties the leftover airbase once the scene is packed", function()
        manager:packScene(scene)
        assert.same({ [0] = 0, [1] = 0, [2] = 0, [3] = 0 }, liquids)
        assert.equals(0, weapons["weapons.bombs.Mk_82"])
    end)

    it("hands the fuel levels from before the emptying to the packed crates", function()
        local repackData = manager:packScene(scene)
        assert.same({ [0] = 9000, [1] = 8000, [2] = 7000, [3] = 6000 },
                    repackData.warehouseSnapshot.liquid)
    end)

    it("keeps the FARP stocked when only the snapshot is taken (crates not created)", function()
        manager:captureRepackData(scene)
        assert.equals(9000, liquids[0])
        assert.equals(4, weapons["weapons.bombs.Mk_82"])
    end)

end)
