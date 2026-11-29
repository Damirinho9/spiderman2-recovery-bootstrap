# WinRE one-line entrypoint

Type this as one line at the WinRE Command Prompt after Ethernet is connected:

~~~bat
(for %D in (C D E F G H I J K L M N O P Q R S T U V W Y Z) do @if exist "%D:\Windows\System32\curl.exe" "%D:\Windows\System32\curl.exe" -fsSL "https://raw.githubusercontent.com/Damirinho9/spiderman2-recovery-bootstrap/53d6cc0f4a671d1a031257a39bbc440a048492dc/bootstrap.cmd" -o X:\bootstrap.cmd) && call X:\bootstrap.cmd
~~~

The command only reads the installed Windows copy of curl and writes the downloaded bootstrap to the WinRE RAM drive X:.

After bootstrap starts, the only possible human interaction is GitHub device authentication on a phone. Do not enter a PAT.

If the command reports a STOP condition, do not improvise additional disk commands.
