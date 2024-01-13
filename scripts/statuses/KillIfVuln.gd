func added(c : Character, si : StatusInstance):
	if c.find_status(si.status.unique_name):
		c.die()
		
