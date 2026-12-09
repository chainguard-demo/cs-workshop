'''import climage module to display images on terminal'''
import sys

from climage import convert


def main():
    '''Take in PNG and output as ANSI to terminal'''
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <image.png>", file=sys.stderr)
        sys.exit(1)
    output = convert(sys.argv[1], is_unicode=True)
    print(output)

if __name__ == "__main__":
    main()

