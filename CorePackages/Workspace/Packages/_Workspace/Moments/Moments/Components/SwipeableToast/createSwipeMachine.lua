local swipeMath = require(script.Parent.swipeMath)

local function createSwipeMachine(flag: boolean)
	local phase = "idle"
	local debounce = false
	local isExpanded = false
	local v = flag

	local function arrive(list)
		if phase == "entering" or phase == "settling" then
			phase = "resting"
			table.insert(list, { kind = "restartTimer" })
		elseif phase == "leaving" then
			phase = "gone"
			table.insert(list, { kind = "exited" })
		end
	end

	local function moveTo(list, target: string, carryVelocity: boolean)
		if v then
			table.insert(list, { kind = "jump", target = target })
			arrive(list)
		else
			table.insert(list, { kind = "spring", target = target, carryVelocity = carryVelocity })
		end
	end

	local function collapse(list) -- 2 equivalent calls inferred from this helper
		if isExpanded then
			isExpanded = false
			table.insert(list, { kind = "collapse" })
		end
	end

	return {
		getPhase = function()
			return phase
		end,
		isExpanded = function()
			return isExpanded
		end,
		setReducedMotion = function(reducedMotion: boolean)
			v = reducedMotion
		end,
		start = function()
			local list = {}
			if phase ~= "idle" then
				return list
			end
			phase = "entering"
			if not v then
				table.insert(list, { kind = "jump", target = "exit" })
			end
			moveTo(list, "rest", false)
			return list
		end,
		press = function()
			local list = {}
			if debounce or phase == "idle" or phase == "leaving" or phase == "gone" then
				return list
			end
			debounce = true
			if phase == "entering" or phase == "settling" then
				table.insert(list, { kind = "stopSpring" })
			end
			return list
		end,
		scroll = function()
			local list = {}
			if not debounce or isExpanded then
				return list
			end
			phase = "dragging"
			isExpanded = true
			table.insert(list, { kind = "expand" })
			table.insert(list, { kind = "pauseTimer" })
			return list
		end,
		release = function(kind: string)
			local list = {}
			if not debounce then
				return list
			end
			debounce = false
			if phase == "dragging" then
				collapse(list) -- inferred equivalent call
				if kind == "dismiss" then
					phase = "leaving"
					table.insert(list, { kind = "dismiss" })
					moveTo(list, "exit", true)
				else
					phase = "settling"
					moveTo(list, "rest", true)
				end
			elseif phase == "entering" or phase == "settling" then
				moveTo(list, "rest", false)
			end
			return list
		end,
		requestExit = function()
			local exit = {}
			if phase == "leaving" or phase == "gone" then
				return exit
			end
			if phase == "idle" then
				phase = "gone"
				table.insert(exit, { kind = "exited" })
				return exit
			end
			debounce = false
			collapse(exit) -- inferred equivalent call
			phase = "leaving"
			table.insert(exit, { kind = "pauseTimer" })
			moveTo(exit, "exit", false)
			return exit
		end,
		settled = function()
			local list = {}
			if not debounce then
				arrive(list)
			end
			return list
		end,
	}
end

return createSwipeMachine