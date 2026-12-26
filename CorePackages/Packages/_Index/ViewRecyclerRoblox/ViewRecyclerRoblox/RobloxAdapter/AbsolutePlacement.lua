local FFlagViewRecyclerReact084 = require(script:FindFirstAncestor("ViewRecyclerRoblox").Flags).FFlagViewRecyclerReact084
local ViewRecyclerRoblox = script:FindFirstAncestor("ViewRecyclerRoblox")
local ViewRecycler = require(ViewRecyclerRoblox.Parent.ViewRecycler)

local CanvasItemPlacer = require(ViewRecyclerRoblox.RobloxAdapter.CanvasItemPlacer)
local EndLimitFrame = require(ViewRecyclerRoblox.RobloxAdapter.EndLimitFrame)
local HostPresentationPhase = require(ViewRecyclerRoblox.RobloxAdapter.HostPresentationPhase)

local AbsolutePlacement = {}

function AbsolutePlacement.new(p, flag: boolean, callback)
	local valuesByKey = {}

	local function releaseEndLimitFrame(value) -- 3 equivalent calls inferred from this helper
		local endLimitFrame = value.endLimitFrame
		if endLimitFrame ~= nil then
			value.endLimitFrame = nil
			endLimitFrame.destroy()
		end
	end

	local function placeEndLimitFrame(state, placement, p2, zIndex: number, originOffset: number?) -- 2 equivalent calls inferred from this helper
		local originOffset2 = originOffset or 0
		local endLimitFrame = state.endLimitFrame
		endLimitFrame.place(
			p2,
			p,
			(placement.mainAxisOffset or 0) + originOffset2,
			placement.mainAxisEndLimit + originOffset2,
			zIndex
		)
		state.originOffset = originOffset
	end

	local function getGeometry(value, p2, p3: number?) -- 3 equivalent calls inferred from this helper
		local state = value.state
		return CanvasItemPlacer.getGeometry(
			state.itemLayout,
			p2,
			p,
			flag or state.index == nil,
			if p3 == nil then 0 else state.contentStartOffset + p3,
			value.geometry
		)
	end

	return {
		place = function(guiObject, placerState, p, state, zIndex, p2): boolean
			local placement = if zIndex then state.canvasPlacement else state.viewportPlacement
			local value = valuesByKey[guiObject]
			if value == nil then
				value = {
					placerState = placerState,
					state = state,
					geometry = {},
					originOffset = nil,
					endLimitFrame = nil,
				}
				valuesByKey[guiObject] = value
			end
			value.placerState = placerState
			value.state = state
			local flag = p2 ~= HostPresentationPhase.Hidden
			local mainAxisEndLimit = placement.mainAxisEndLimit
			if mainAxisEndLimit ~= nil then
				local geometry = getGeometry(value, { -- inferred equivalent call
					mainAxisOffset = 0,
					mainAxisLength = placement.mainAxisLength,
					zIndex = placement.zIndex,
				})
				local endLimitFrame = value.endLimitFrame or EndLimitFrame.new()
				value.endLimitFrame = endLimitFrame
				CanvasItemPlacer.place(guiObject, endLimitFrame.instance, geometry, placerState, flag)

				placeEndLimitFrame(value, placement, p, guiObject.ZIndex, if zIndex then callback() else nil) -- inferred equivalent call
				return flag
			end
			local originOffset = if zIndex then callback() else nil
			CanvasItemPlacer.place(guiObject, p, getGeometry(value, placement, originOffset), placerState, flag) -- inferred equivalent call
			releaseEndLimitFrame(value) -- inferred equivalent call
			value.originOffset = originOffset

			return flag
		end,
		remove = function(p)
			local value = valuesByKey[p]
			if value ~= nil then
				valuesByKey[p] = nil

				if FFlagViewRecyclerReact084 then
					local endLimitFrame = value.endLimitFrame
					if endLimitFrame ~= nil and p.Parent == endLimitFrame.instance then
						p.Parent = endLimitFrame.instance.Parent
					end
				end
				releaseEndLimitFrame(value) -- inferred equivalent call
			end
		end,
		setConfiguration = function(a, b)
			p = a
			flag = b
		end,
		setOriginOffset = function(originOffset)
			for guiObject, value in valuesByKey do
				if value.originOffset ~= nil and value.originOffset ~= originOffset then
					local endLimitFrame = value.endLimitFrame
					if endLimitFrame ~= nil then
						placeEndLimitFrame( -- inferred equivalent call
							value,
							value.state.canvasPlacement,
							endLimitFrame.instance.Parent,
							guiObject.ZIndex,
							originOffset
						)
					else
						local geometry = getGeometry(value, value.state.canvasPlacement, originOffset) -- inferred equivalent call
						CanvasItemPlacer.updatePosition(guiObject, geometry, value.placerState)
						value.originOffset = originOffset
					end
				end
			end
		end,
		destroy = function()
			for _, value in valuesByKey do
				releaseEndLimitFrame(value) -- inferred equivalent call
			end

			table.clear(valuesByKey)
		end,
	}
end

return AbsolutePlacement