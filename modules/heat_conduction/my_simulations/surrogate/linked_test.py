#!/usr/bin/env python3
"""
This is a script to test the LinkExternalCode program by returning the most
recent timestep for which a VPP has been saved.
"""
import os
import sys

debug = False

def main(filename_base: str, n_digits: int) -> int:
    i = -1
    file_found = True
    while file_found:
        istr = str(i + 1)
        while len(istr) < n_digits:
            istr = '0' + istr
        filename = filename_base + istr + '.csv'
        if os.path.exists(filename):
            i += 1
        else:
            file_found = False
    if i < 0:
        raise FileNotFoundError(f"No filenames with a '{filename_base}' base found.")
    return i

if __name__ == "__main__":
    if debug:
        args = ["linked_test.py", "-f", "/Users/6ig/projects/moose/modules/heat_conduction/my_simulations/surrogate/simple2_out_temperatures_"]
    else:
        args = sys.argv
    
    filename_base = os.getcwd() + "/simple2_out_temperatures_"
    n_digits = 4
    
    while len(args) > 1:
        arg = args.pop(1)
        if arg == "-f" or arg == "--filename":
            filename_base = args[1]
        if arg == "-n" or arg == "--n_digits":
            n_digits = args[1]
        args.pop(1)
    
    ilast = main(filename_base=filename_base, n_digits=n_digits)
    print(ilast)