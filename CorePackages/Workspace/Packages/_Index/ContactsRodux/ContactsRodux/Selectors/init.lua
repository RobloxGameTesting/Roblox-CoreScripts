return function(p)
	return {
		sortContacts = require(script.sortContacts)(p),
		getPhoneNumber = require(script.getPhoneNumber),
	}
end