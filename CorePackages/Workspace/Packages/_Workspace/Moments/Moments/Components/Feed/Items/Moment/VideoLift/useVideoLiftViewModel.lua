local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local Signals = require(parent.Signals)

local getCommentsSheetStore = require(Moments.Components.Comments.Sheet.getCommentsSheetStore)
local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local MomentContext = require(script.Parent.Parent.MomentContext)
local computeVideoLiftLayout = require(script.Parent.computeVideoLiftLayout)

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local usePreferences = Foundation.Hooks.usePreferences
local useTokens = Foundation.Hooks.useTokens
local getSmartFillScaleType = MomentsCommon.Utils.getSmartFillScaleType

local FFlagMomentsSmartVideoFill = MomentsCommon.Flags.FFlagMomentsSmartVideoFill

local udim = UDim2.fromScale(1, 1)
local udim_2 = UDim2.fromScale(0.5, 0.5)

local function scaleLayout(data, p: number) -- 1 equivalent call inferred from this helper
	return {
		scale = 1 + (data.scale - 1) * p,
		offsetY = data.offsetY * p,
		cornerRadius = data.cornerRadius * p,
	}
end

local function useSettlingLayout(computed, time_200: number)
	local state, setState = React.useBinding(computed(false))

	React.useLayoutEffect(function()
		local heartbeatConnection
		local function stopSettling() -- 3 equivalent calls inferred from this helper
			if heartbeatConnection ~= nil then
				heartbeatConnection:Disconnect()
				heartbeatConnection = nil
			end
		end

		local function settle()
			local value = state:getValue()
			if value == nil or heartbeatConnection ~= nil then
				return
			end
			if time_200 <= 0 then
				setState(nil)
				return
			end

			local elapsed = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
				elapsed += dt
				local progress = elapsed / time_200
				if progress >= 1 then
					stopSettling() -- inferred equivalent call
					setState(nil)
				else
					local value2 = TweenService:GetValue(progress, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
					setState(scaleLayout(value, 1 - value2)) -- inferred equivalent call
				end
			end)
		end

		local effect = Signals.createEffect(function(p)
			local result = computed(p)
			if result == nil then
				settle()
			else
				stopSettling() -- inferred equivalent call

				setState(result)
			end
		end)
		return function()
			stopSettling() -- inferred equivalent call
			effect()
		end
	end, { computed, time_200, state, setState })

	return state
end

local function useVideoLiftViewModel(p: string?)
	local tokens = useTokens()
	local small = tokens.Padding.Small
	local medium = tokens.Radius.Medium
	local time_200 = if usePreferences().reducedMotion then 0 else tokens.Time.Time_200
	local controller = MomentContext.useMoment().controller

	local result = React.useMemo(function()
		local signal, fn = Signals.createSignal(0)
		local signal2, fn2 = Signals.createSignal(Vector2.zero)
		return {
			getTop = signal,
			getSize = signal2,
			onChanged = function(guiObject)
				fn(guiObject.AbsolutePosition.Y)
				fn2(guiObject.AbsoluteSize)
			end,
		}
	end, {})

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p2)
			local commentsSheetStore = getCommentsSheetStore(false)
			if p == nil or commentsSheetStore.getFeedItemId(p2) ~= p then
				return nil
			end
			local videoLift = commentsSheetStore.getVideoLift(p2)
			if videoLift == nil then
				return nil
			end
			return computeVideoLiftLayout({
				lift = videoLift,
				itemTop = result.getTop(p2),
				itemSize = result.getSize(p2),
				resolution = if controller ~= nil then controller.getState(p2).resolution else nil,

				scaleType = if FFlagMomentsSmartVideoFill
					then getSmartFillScaleType(
						GetMomentsPreferencesStore(false).getMediaScaleType(p2),
						result.getSize(p2),
						if controller ~= nil then controller.getState(p2).resolution else nil
					)
					else GetMomentsPreferencesStore(false).getMediaScaleType(p2),
				padding = small,
				cornerRadius = medium,
			})
		end)
	end, { p or false, controller or false, result, small, medium })

	local settlingLayout = useSettlingLayout(computed, time_200)

	return React.useMemo(function()
		return {
			size = settlingLayout:map(function(value)
				return if value ~= nil then UDim2.fromScale(value.scale, value.scale) else udim
			end),
			position = settlingLayout:map(function(value)
				return if value ~= nil then UDim2.new(0.5, 0, 0.5, value.offsetY) else udim_2
			end),
			mediaSurface = {
				cornerRadius = settlingLayout:map(function(value)
					return UDim.new(0, if value ~= nil then value.cornerRadius else 0)
				end),
			},
			onItemRectChanged = result.onChanged,
		}
	end, { settlingLayout, result })
end

return useVideoLiftViewModel