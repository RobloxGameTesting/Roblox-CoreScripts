local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)

local ReportSizeContext = require(RecycledInlineLayout.Adapter.ReportSizeContext)
local Reactive = require(RecycledInlineLayout.Utils.Reactive)

local flag = false

local function useReportedSize(state)
	local reportSize = React.useContext(ReportSizeContext)
	local reportSize2 = reportSize or nil

	React.useLayoutEffect(function()
		if reportSize2 == nil then
			if not flag then
				flag = true
				warn("useReportedSize does nothing outside an Atomic Leaf's view (a Leaf without split)")
			end
			return
		end
		local currentState = Reactive.peek(state)
		if currentState ~= nil then
			reportSize2(currentState)
		end
	end)

	React.useLayoutEffect(function()
		if reportSize2 == nil then
			return nil
		end
		local function reportValue(vector2: Vector2?) -- 1 equivalent call inferred from this helper
			if vector2 ~= nil then
				reportSize2(vector2)
			end
		end
		local state2 = state
		if Reactive.isBinding(state2) then
			return React.__subscribeToBinding(state2, reportValue)
		elseif Reactive.isSignal(state2) then
			return Signals.createEffect(function(p)
				reportValue(state2(p)) -- inferred equivalent call
			end)
		end
		return nil
	end, { reportSize2, state })
end

return useReportedSize