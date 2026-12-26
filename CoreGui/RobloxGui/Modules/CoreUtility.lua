local CoreUtility = {}
local defineFastInt = game:DefineFastInt("WaitForChildOfClassTimeout", 0)

if defineFastInt > 0 then
	function CoreUtility.waitForChildOfClass(instance, className)
		local firstChildOfClass = instance:FindFirstChildOfClass(className)
		local endTime = tick() + defineFastInt
		while not firstChildOfClass and tick() < endTime do
			task.wait()
			firstChildOfClass = instance:FindFirstChildOfClass(className)
		end
		return firstChildOfClass
	end
else
	function CoreUtility.waitForChildOfClass(instance, className)
		local firstChildOfClass = instance:FindFirstChildOfClass(className)
		while not firstChildOfClass or firstChildOfClass.ClassName ~= className do
			firstChildOfClass = instance.ChildAdded:Wait()
		end
		return firstChildOfClass
	end
end

function CoreUtility.waitForChildWhichIsA(instance, className)
	local firstChildWhichIsA = instance:FindFirstChildWhichIsA(className)
	while not firstChildWhichIsA or not firstChildWhichIsA:IsA(className) do
		firstChildWhichIsA = instance.ChildAdded:Wait()
	end
	return firstChildWhichIsA
end

return CoreUtility