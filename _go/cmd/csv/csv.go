package main

import (
	"bufio"
	"encoding/csv"
	"fmt"
	"os"
	"regexp"
	"strconv"
	"strings"

	"github.com/fatih/color"
)

var (
	help    = false
	verbose = false
	header  = true
	quotes  = false

	regexFilePath    = regexp.MustCompile("^(-i|--input)=(.*)$")
	regexPlaceholder = regexp.MustCompile(regexp.QuoteMeta("{") + "(-?[0-9]+)" + regexp.QuoteMeta("}"))
)

func main() {

	//
	// args
	//

	filePath := ""
	args := make([]string, 0)
	for _, arg := range os.Args[1:] {

		if m := regexFilePath.FindStringSubmatch(arg); m != nil {
			filePath = m[2]
			continue
		}

		switch arg {
		case "-h", "--help":
			help = true
			break
		case "--no-header":
			header = false
		case "-v", "--verbose":
			verbose = true
		case "-q", "--quotes":
			quotes = true
		default:
			args = append(args, arg)
		}
	}

	var output string
	if len(args) == 1 {
		output = args[0]
	} else if len(args) > 1 {
		output = "{" + strings.Join(args, "},{") + "}"
	}
	logInfo("output: %s", output)

	//
	// csv reader from stdin or from profided file
	//

	var fileName string
	var csvReader *csv.Reader
	if filePath == "" {

		fileName = "stdin"
		logInfo("reading %s", fileName)

		reader := bufio.NewReader(os.Stdin)
		csvReader = csv.NewReader(reader)

	} else {

		fileName = fmt.Sprintf("csv file '%s'", filePath)
		logInfo("reading %s", fileName)

		csvFile, err := os.Open(filePath)
		if err != nil {
			logError("unable to read %s: %s", fileName, err)
			os.Exit(1)
		}
		defer csvFile.Close()

		csvReader = csv.NewReader(csvFile)
	}

	//
	// read
	//

	csvRecords, err := csvReader.ReadAll()
	if err != nil {
		logError("unable to parse %s: %s", fileName, err)
		os.Exit(1)
	}

	var nbColumn int
	if len(csvRecords) > 0 {
		nbColumn = len(csvRecords[0])
	}

	var headers []string
	var maxHeader int
	if header {
		headers = csvRecords[0]
		for _, header := range headers {
			if maxHeader < len(header) {
				maxHeader = len(header)
			}
		}
		csvRecords = csvRecords[1:]
	}
	nbRecord := len(csvRecords)
	logInfo("found %d csv records", nbRecord)

	//
	// show only headers
	//

	if output == "" {
		fmt.Printf("\ndescribe %s: \n", fileName)

		for i := 0; i < nbColumn; i++ {
			placeholder := fmt.Sprintf("{%d}", (i + 1))
			placeholder = fmt.Sprintf("%5s", placeholder)
			placeholder = color.CyanString(placeholder)

			var header string
			if i < len(headers) {
				header = headers[i]
			}

			var value string
			if nbRecord > 0 && i < len(csvRecords[0]) {
				value = csvRecords[0][i]
			}

			if headers != nil {
				if nbRecord > 0 {
					fmt.Printf(" %s :: %-"+strconv.Itoa(maxHeader)+"s :: %s \n", placeholder, header, value)
				} else {
					fmt.Printf(" %s :: %-"+strconv.Itoa(maxHeader)+"s \n", placeholder, header)
				}
			} else if nbRecord > 0 {
				fmt.Printf(" %s :: %s \n", placeholder, value)
			} else {
				fmt.Printf(" %s \n", placeholder)
			}
		}
		fmt.Printf("\n")
		os.Exit(0)
	}

	//
	// process
	//

	if len(csvRecords) == 0 {
		os.Exit(0)
	}

	number, err := strconv.Atoi(output)
	if err == nil {
		columnNumber := getColumnNumber(number, nbColumn)
		for _, csvRecord := range csvRecords {
			if quotes {
				if columnNumber == 0 {
					fmt.Printf("\"%s\"\n", strings.Join(csvRecord, "\",\""))
				} else {
					fmt.Printf("\"" + csvRecord[columnNumber-1] + "\"\n")
				}
			} else {
				if columnNumber == 0 {
					fmt.Printf("%s\n", strings.Join(csvRecord, ","))
				} else {
					fmt.Printf(csvRecord[columnNumber-1] + "\n")
				}
			}
		}
	} else {

		extracts := make([]func([]string) string, 0)

		finalOutput := output
		for m := regexPlaceholder.FindStringSubmatch(finalOutput); m != nil; m = regexPlaceholder.FindStringSubmatch(finalOutput) {
			columnNumber, err := strconv.Atoi(m[1])
			if err != nil {
				logError("unable to decode placeholder", err)
			}
			columnNumber = getColumnNumber(columnNumber, nbColumn)
			finalOutput = strings.Replace(finalOutput, m[0], "%s", 1)
			extracts = append(extracts, func(csvRecord []string) string {
				if quotes {
					return `"` + csvRecord[columnNumber-1] + `"`
				}
				return csvRecord[columnNumber-1]
			})
		}

		for _, csvRecord := range csvRecords {

			values := make([]any, 0, len(extracts))
			for _, extract := range extracts {
				values = append(values, extract(csvRecord))
			}
			fmt.Printf(finalOutput+"\n", values...)
		}
	}
}

func getColumnNumber(number int, nbColumn int) int {
	columnNumber := number
	logInfo("columnNumber = %d", columnNumber)
	if columnNumber < 0 {
		columnNumber = (nbColumn * ((nbColumn - 1 - columnNumber) / nbColumn)) + columnNumber + 1
	} else if columnNumber > 0 {
		columnNumber = columnNumber - (nbColumn * ((columnNumber - 1) / nbColumn))
	}
	logInfo("%d >>> %d columns >>> column %d", number, nbColumn, columnNumber)
	return columnNumber
}

func logInfo(msg string, args ...any) {
	if verbose {
		fmt.Fprintf(os.Stderr, color.HiWhiteString("[csv] "+msg+" \n", args...))
	}
}

func logError(msg string, args ...any) {
	fmt.Fprintf(os.Stderr, color.RedString("[error] "+msg+" \n", args...))
}

func usage() {
	fmt.Printf(`
	Usage:
	  cat CSV_FILE | csv [OPTIONS] NUMBER
	  cat CSV_FILE | csv [OPTIONS] STRING_FORMAT
	  csv [OPTIONS] CSV_FILE NUMBER
	  csv [OPTIONS] CSV_FILE STRING_FORMAT
	
	Options:
	  -h / --help      : show this help
	  -v / --verbose   : verbose mode
	       --no-header : no header in csv file
	
	Examples:
	  csv file.csv 3
	  csv file.csv -3
	  csv file.csv 'first: {1}, last: {-1}'
	  cat file.csv | csv 3
	  cat file.csv | csv -1
	  cat file.csv | csv 'first: {1}, last: {-1}'

	  Outputs:
	  number: print n-th column
	   - starts from 1 ( 3 = third column )
	   - negative starts from last ( -1 = last column )
	  string-format: print string output
	   - use '{n}' placeholder for column n-th
	
	`)
}
