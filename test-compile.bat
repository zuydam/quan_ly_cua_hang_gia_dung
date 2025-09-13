@echo off
echo Testing compilation...

REM Set classpath
set CLASSPATH=web\WEB-INF\lib\*;src\java

REM Compile OpenAIClient
javac -cp "%CLASSPATH%" src\java\util\OpenAIClient.java

REM Compile AIAssistantServlet
javac -cp "%CLASSPATH%" src\java\controller\AIAssistantServlet.java

echo Compilation test completed.
pause 