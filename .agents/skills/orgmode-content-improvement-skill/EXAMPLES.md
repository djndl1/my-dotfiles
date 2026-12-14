# Examples

## Example 1: Fix a single file

**Before** (`sample.org`):
```
* Why not Relational

- The CAP Theorem: any distributed data store can provide at most two of the following three guarantees 
  + /Consistency/: Every read receives the most recent write or an error.
  + /Availability/: Every request received by a non-failing node in the system must result in a response, 
  without the guarantee that it contains the most recent version of the data[
  + /Partition tolerance/: The system continues to operate despite an arbitrary number of messages being dropped 
    (or delayed) by the network between nodes.
```

**After** (`sample.org`):
```
* Why not Relational

- The CAP Theorem: any distributed data store can provide at most two of the following three guarantees 
  + /Consistency/: Every read receives the most recent write or an error.
  + /Availability/: Every request received by a non-failing node in the system must result in a response, 
  without the guarantee that it contains the most recent version of the data.
  + /Partition tolerance/: The system continues to operate despite an arbitrary number of messages being dropped 
    (or delayed) by the network between nodes.
```

## Example 2: Batch processing

```bash
content-improve /path/to/*.org
```

The command reads each `.org` file, applies the predefined grammar fixes, and overwrites the files in place.

## Example 3: Using a custom script

```bash
node scripts/fix-typos.js /path/to/file.org
```

The script scans the file for common misspellings (e.g., "teh" → "the", "recieve" → "receive") and reports the changes.