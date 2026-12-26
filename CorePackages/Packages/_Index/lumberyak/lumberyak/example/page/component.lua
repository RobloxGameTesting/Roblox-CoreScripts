local result = require(script.Parent.pageLogger):new()
result:setContext({ bar = "bar" })

return function(): string
	result:info("calling {root} {foo} {bar}")
	return "done"
end