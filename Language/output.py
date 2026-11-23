import csv
import os
import sys

languageCSV='./Languages.csv'

languageKeysList={
	'index':[],
	'text':[],
	'count':0,
}
languageValsList={}
languageKeyValList={}

def checkKeyValDuplicate():
	isCheckedDuplicate=False
	languageTempList=[]
	print("Checking Key Val Duplicate...", end=" ")
	
	for i,key in enumerate(languageKeysList['text']):
		if key in languageTempList:
			dupIndex=languageKeysList['text'].index(key)
			isCheckedDuplicate=True
			print(f"\n!!! Warning: Key duplicate: {languageKeysList['index'][i]} -> {key}  ^  {languageKeysList['index'][dupIndex]} -> {languageKeysList['text'][dupIndex]}", end="")
		else:
			languageTempList.append(key)
	for lan in languageValsList:
		languageTempList=[]
		for i,val in enumerate(languageValsList[lan]['text']):
			if val in languageTempList:
				isCheckedDuplicate=True
				dupIndex=languageValsList[lan]['text'].index(val)
				print(f"\n!!! Warning: Val duplicate: {lan} / {languageValsList[lan]['index'][i]} -> {languageKeysList['text'][i]}={val}  ^  {languageValsList[lan]['index'][dupIndex]} -> {languageKeysList['text'][dupIndex]}={languageValsList[lan]['text'][dupIndex]}", end="")
			else:
				languageTempList.append(val)
	if not isCheckedDuplicate:
		print("Pass!")
	else:
		print("\nWarning!")

def checkKeyValOverLength():
	buttonOverLength=24
	dialogOverLength=512
	isCheckedOverLength=False
	print("Checking Key Val Over Length...", end=" ")

	for i,key in enumerate(languageKeyValList):
		for lan in languageKeyValList[key]:
			val=languageKeyValList[key][lan]
			keyLength=len(key.encode('utf-8'))
			valLength=len(val.encode('utf-8'))
			if keyLength <= buttonOverLength:
				# Button lengh 24
				if valLength > buttonOverLength:
					isCheckedOverLength=True
					print(f"\n!!! Warning: Val over length: {i+1} {key} <Length: {keyLength}> -> {lan} / {val}  <Length: {valLength}>", end="")
			else:
				# Dialog length 512
				if valLength > dialogOverLength:
					isCheckedOverLength=True
					print(f"\n!!! Warning: Val over length: {i+1} {key} <Length: {keyLength}> -> {lan} / {val}  <Length: {valLength}>", end="")

	if not isCheckedOverLength:
		print("Pass!")
	else:
		print("\nWarning!")

def validStrLength(t):
	buttonOverLength=24
	buttonLengthRange=32
	dialogOverLength=512
	s=t.encode('utf-8')
	if(len(s) < buttonLengthRange):
		if(len(s) <= buttonOverLength):
			return True
		else:
			return False
	else:
		if(len(s) <= dialogOverLength):
			return True
		else:
			return False


def outputLanguage(data):
	header=data[0]
	contents=data[1:]
	for i,lan in enumerate(header): # 每列一种语言，第0列为key，第1列以后为语言
		if i==0:
			continue
		curLan=[]
		languageKeysList['count']+=1
		languageValsList[lan]={'index':[], 'text':[]}
		for j,cur in enumerate(contents): # 每行一条语句，第0行为语言名
			key=cur[0]
			val=cur[i]
			if key and not key.startswith('//'):
				if not key in languageKeyValList:
					languageKeyValList[key]={}
				languageKeyValList[key][lan]=val
				if val:
					curLan.append(f'{key}={val}')
					if languageKeysList['count']<=1:
						languageKeysList['index'].append(j+2)
						languageKeysList['text'].append(key)
					languageValsList[lan]['index'].append(j+2)
					languageValsList[lan]['text'].append(val)
		f=open(f'{lan}.txt','w',encoding='utf-8')
		f.write('\n'.join(curLan))
		f.close()

def main():
	languageData=None
	print('Loading Language CSV...')
	with open(languageCSV, 'r', encoding='utf-8-sig') as f:
		reader = csv.reader(f)
		languageData = list(reader)
	print('Outputing Language data...')
	outputLanguage(languageData)
	print('Output Language Success!')
	checkKeyValDuplicate()
	checkKeyValOverLength()
	os.system('pause')


if __name__ == '__main__':
	main()