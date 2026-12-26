return function(object, text)
	for i = 1, #text do
		object:sendText(text:sub(i, i))
	end

	wait(0)
end