local function noOpt() end

return function()
	return function(p)
		assert(p, "expected externalPolicy")

		return {
			read = function()
				return p
			end,

			onPolicyChanged = function(onEvent)
				onEvent = onEvent or noOpt
				return Instance.new("BindableEvent").Event:Connect(onEvent)
			end,
		}
	end
end