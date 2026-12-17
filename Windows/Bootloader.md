# Repair Windows Boot Loader

Boot from a Windows installation USB (or WinPE, see [WinPE](WinPE.md)), select **Repair your computer > Troubleshoot > Command Prompt**.

## Legacy BIOS / MBR

```cmd
bootrec /fixmbr
bootrec /fixboot
bootrec /scanos
bootrec /rebuildbcd
```

> `bootrec /fixboot` may return "Access is denied" on newer Windows versions; on UEFI systems use `bcdboot` instead.

## UEFI / GPT

Recreate the boot files on the EFI system partition with `bcdboot`:

```cmd
diskpart
list volume
rem Find the FAT32 EFI system partition (about 100-500 MB) and assign a letter
select volume <n>
assign letter=S
exit

rem C: = Windows volume (it may have another letter in the recovery environment)
bcdboot C:\Windows /s S: /f UEFI
```

## References

* <https://learn.microsoft.com/en-us/troubleshoot/windows-client/performance/windows-boot-issues-troubleshooting>
* <https://learn.microsoft.com/en-us/windows-hardware/manufacture/desktop/bcdboot-command-line-options-techref-di>
