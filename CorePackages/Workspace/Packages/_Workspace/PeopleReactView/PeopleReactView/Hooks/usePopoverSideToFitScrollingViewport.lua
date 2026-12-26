local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)

local PopoverSide = Foundation.Enums.PopoverSide

local function choosePopoverSideForViewport(
	p,
	p2,
	y: number,
	y2: number,
	absolutePositionY: number,
	y3: number,
	p3: number,
	p4: number
)
	if p3 <= 0 then
		return p
	end

	local sum = p3 + p4
	local difference = y - absolutePositionY
	local difference2 = y3 - y2

	local function spaceFor(p): number -- 1 equivalent call inferred from this helper
		return if p == PopoverSide.Top then difference else difference2
	end

	local function fits(p): boolean -- 2 equivalent calls inferred from this helper
		return spaceFor(p) >= sum -- inferred equivalent call
	end

	local v = if p2 ~= nil then p2 else p
	if fits(v) then -- inferred equivalent call
		return v
	end

	local v2 = if v == PopoverSide.Top then PopoverSide.Bottom else PopoverSide.Top
	if fits(v2) then -- inferred equivalent call
		return v2
	end

	return if difference < difference2 then PopoverSide.Bottom else PopoverSide.Top
end

local function usePopoverSideToFitScrollingViewport(flag: boolean, p, p2, p3: number, p4: number)
	local signalState = SignalsReact.useSignalState(GetScrollingFrameStore)
	local state, setState = React.useState(nil)

	React.useEffect(function()
		if not flag then
			setState(nil)
			return
		end

		local function updateSide()
			local current = p2.current
			if not current then
				return
			end

			local absolutePositionY = signalState.getAbsolutePositionY(false)
			local absoluteSizeY = signalState.getAbsoluteSizeY(false)
			if absoluteSizeY <= 0 then
				return
			end

			local y = current.AbsolutePosition.Y
			local y2 = y + current.AbsoluteSize.Y
			local sum = absolutePositionY + absoluteSizeY

			setState(function(p5)
				return choosePopoverSideForViewport(
					p,
					p5,
					y,
					y2,
					absolutePositionY,
					sum,
					p3,
					p4
				)
			end)
		end

		local effect = Signals.createEffect(function(p)
			local _canvasPositionY = signalState.getCanvasPositionY(p)
			local _absolutePositionY = signalState.getAbsolutePositionY(p)
			local _absoluteSizeY = signalState.getAbsoluteSizeY(p)

			updateSide()
		end)

		local connections = {}
		if p2.current then
			table.insert(
				connections,
				p2.current:GetPropertyChangedSignal("AbsolutePosition"):Connect(updateSide)
			)

			table.insert(
				connections,
				p2.current:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSide)
			)
		end

		return function()
			effect()
			for _, connection in connections do
				connection:Disconnect()
			end
		end
	end, { flag, p, p3, p4, signalState })

	return flag and state or p
end

return usePopoverSideToFitScrollingViewport