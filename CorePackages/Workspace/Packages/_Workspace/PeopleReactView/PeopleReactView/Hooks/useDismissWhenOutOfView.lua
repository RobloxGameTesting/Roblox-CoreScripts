local PeopleReactView = script:FindFirstAncestor("PeopleReactView")
local parent = PeopleReactView.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local GetScrollingFrameStore = require(PeopleReactView.Stores.GetScrollingFrameStore)

local function isGuiObjectOutOfScrollingFrameView(
	y: number,
	y2: number,
	absolutePositionY: number,
	absoluteSizeY: number
): boolean -- 1 equivalent call inferred from this helper
	local sum = absolutePositionY + absoluteSizeY

	return absolutePositionY > y + y2 or sum < y
end

local function useDismissWhenOutOfView(flag: boolean, callback, p)
	local signalState = SignalsReact.useSignalState(GetScrollingFrameStore)

	React.useEffect(function()
		if not flag then
			return
		end

		local done = false

		local function dismissIfOutOfView()
			if done then
				return
			end

			local current = p.current
			if not current then
				return
			end

			local absoluteSizeY = signalState.getAbsoluteSizeY(false)
			if absoluteSizeY <= 0 then
				return
			end

			if isGuiObjectOutOfScrollingFrameView( -- inferred equivalent call
				current.AbsolutePosition.Y,
				current.AbsoluteSize.Y,
				signalState.getAbsolutePositionY(false),
				absoluteSizeY
			) then
				done = true
				callback()
			end
		end

		local effect = Signals.createEffect(function(p)
			local _canvasPositionY = signalState.getCanvasPositionY(p)
			local _absolutePositionY = signalState.getAbsolutePositionY(p)
			local _absoluteSizeY = signalState.getAbsoluteSizeY(p)

			dismissIfOutOfView()
		end)

		local absolutePositionChangedConnection
		if p.current then
			absolutePositionChangedConnection = p.current
				:GetPropertyChangedSignal("AbsolutePosition")
				:Connect(dismissIfOutOfView)
		end

		return function()
			effect()
			if absolutePositionChangedConnection then
				absolutePositionChangedConnection:Disconnect()
			end
		end
	end, { flag, callback, signalState })
end

return useDismissWhenOutOfView