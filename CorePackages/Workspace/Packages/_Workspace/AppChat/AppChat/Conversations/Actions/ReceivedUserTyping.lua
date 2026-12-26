local SetUserTyping = require(script.Parent.SetUserTyping)

local count = 0

return function(a, b)
	return function(object)
		spawn(function()
			count += 1
			local thisCount = count

			object:dispatch(SetUserTyping(a, b, true))

			wait(8)

			if count == thisCount then
				object:dispatch(SetUserTyping(a, b, false))
			end
		end)
	end
end