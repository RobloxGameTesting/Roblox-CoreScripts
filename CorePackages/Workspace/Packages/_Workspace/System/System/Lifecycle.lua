local System = script:FindFirstAncestor("System")
local parent = System.Parent
local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createEffect = Signals.createEffect

local Lifecycle = {}
Lifecycle.__index = Lifecycle

function Lifecycle.new(p)
	local self = (setmetatable({}, Lifecycle))

	local defaultVisible = false
	local defaultEnabled = false

	if p then
		defaultVisible = p.defaultVisible
		defaultEnabled = p.defaultEnabled
	end

	local signal, setVisible = createSignal(defaultVisible)
	local signal2, setEnabled = createSignal(defaultEnabled)

	self.getVisible = signal
	self.setVisible = setVisible
	self.getEnabled = signal2
	self.setEnabled = setEnabled

	local list = {}
	local list2 = {}

	local effect = createEffect(function(p)
		local result = signal(p)
		if self.getEnabled(false) then
			for _, item in list do
				local result2 = item(result)
				if type(result2) == "boolean" and result2 ~= result then
					setVisible(result2)
					return
				end
			end
		end
	end)

	local effect2 = createEffect(function(p)
		local result = signal2(p)
		for _, item in list2 do
			item(result)
		end
	end)

	function self:dispose()
		effect()
		effect2()
	end

	function self.onVisibilityChanged(_, callback)
		table.insert(list, callback)

		return function()
			local index = table.find(list, callback)
			if index then
				table.remove(list, index)
			end
		end
	end

	function self.onEnabledChanged(_, callback)
		table.insert(list2, callback)
		callback(signal2(false))
		return function()
			local index = table.find(list2, callback)
			if index then
				table.remove(list2, index)
			end
		end
	end

	return self
end

return Lifecycle