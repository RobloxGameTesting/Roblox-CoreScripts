local ReactSceneUnderstanding = script:FindFirstAncestor("ReactSceneUnderstanding")

local React = require(ReactSceneUnderstanding.Parent.React)

local useEffect = React.useEffect

local function useTimedLoop(duration: number, callback)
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
	end, { duration, callback })
end

return useTimedLoop