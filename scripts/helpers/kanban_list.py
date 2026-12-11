import os, sys

default_categories = ['todo', 'in_progress', 'testing']
categories_to_list = default_categories

if len(sys.argv) > 1:
	categories_to_list = sys.argv[1:]

for category in categories_to_list:
	if os.path.exists(category) and os.path.isdir(category):
		print('\033[1;36m# {}\033[0m'.format(category))
		for file in [f for f in os.listdir(category) if os.path.isfile(os.path.join(category, f))]:
			print(file[:-3].replace('_', ' '))
		print('')
