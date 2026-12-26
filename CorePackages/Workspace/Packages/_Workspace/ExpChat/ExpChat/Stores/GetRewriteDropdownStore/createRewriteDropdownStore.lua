local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

return function()
	local signal, fn = createSignal(nil)
	local signal2, setComponentId = createSignal(nil)

	local function toggleDropdown(p: string)
		fn(function(p2)
			return if p2 ~= p then p else nil
		end)
	end

	return {
		getOpenMessageId = signal,
		getComponentId = signal2,
		toggleDropdown = toggleDropdown,
		setComponentId = setComponentId,
	}
end