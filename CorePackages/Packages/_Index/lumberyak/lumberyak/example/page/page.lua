local pageLogger = require(script.Parent.pageLogger)
local component = require(script.Parent.component)

local Page = {}

function Page.init(parent)
	pageLogger:setParent(parent)
end
function Page.doSomething()
	pageLogger:info("calling {root} {foo}")
	return component()
end

return Page