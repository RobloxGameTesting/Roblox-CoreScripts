local Songbird = script:FindFirstAncestor("Songbird")

local Cryo = require(Songbird.Parent.Cryo)
local React = require(Songbird.Parent.React)

local useEffect = React.useEffect

local function useTimer(duration: number, callback, options)
	useEffect(function()
		local running = true

		task.spawn(function()
			while running do
				task.wait(duration)

				if not running then
					break
				end

				callback()
			end
		end)

		return function()
			running = false
		end
	end, Cryo.Dictionary.join({ duration, callback }, options or {}))
end

return useTimer