local parent = script.Parent

local currentCallback

local function register(callback)
	currentCallback = callback
	return function()
		if currentCallback == callback then
			currentCallback = nil
		end
	end
end

local function confirm(callback, callback2)
	(currentCallback or require(parent.LeaveRobloxDialogPresenter).show)(callback, callback2)
end

return {
	register = register,
	confirm = confirm,
}