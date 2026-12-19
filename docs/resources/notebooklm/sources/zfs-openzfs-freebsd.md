# Almacenamiento ZFS — OpenZFS (Performance, Tuning y Conceptos) + FreeBSD Handbook ZFS

> Fuentes oficiales abiertas: `openzfs/openzfs-docs@master` (2ae3b49d123b) + `freebsd/freebsd-doc` (Handbook ZFS)


<!-- source: openzfs-docs/Basic Concepts/Copy-on-write.rst -->

# Copy-on-Write

Almost everything distinctive about ZFS follows from one rule: **a block that is in use is never overwritten.** Changing data means writing it somewhere else and then switching over to the new version. Understanding that rule makes the rest of ZFS — snapshots, `zfs send`, self-healing, the absence of `fsck` — stop looking like separate features and start looking like consequences.

## The tree

A pool is one large tree. Leaves hold data; interior nodes hold *block pointers*, each of which records where a child lives, how big it is, and — the part that matters — its checksum. A block's checksum is therefore stored in its parent, not next to the block itself, so a damaged block cannot vouch for itself.

At the root sits the **uberblock**. Everything in the pool is reachable from it.

## Writing something

Modifying a block in the middle of the tree cannot happen in place, so ZFS:

1.  writes the new data to free space;
2.  writes a new version of the parent, pointing at the new block;
3.  repeats up the tree, since each parent's checksum has now changed;
4.  finally writes a new uberblock.

<div style="margin:1.75em 0">
<div style="overflow-x:auto">
<svg id="cow-diagram" viewBox="0 0 600 410" width="100%"
     style="max-width:600px;height:auto" role="img"
     aria-label="A ZFS block tree being updated. Modifying data block D4
     causes a new copy of D4 to be written, then a new copy of its parent
     indirect block, then a new root block, then a new uberblock. Those
     four old blocks are superseded; every other block is referenced by
     the new tree rather than copied.">
  <style>
    #cow-diagram { --cow-new: #1f7a4d; --cow-sup: #c2410c; }
    @media (prefers-color-scheme: dark) {
      #cow-diagram { --cow-new: #56c98d; --cow-sup: #fb923c; }
    }
    #cow-diagram .cow-box { fill: currentColor; fill-opacity: .05;
      stroke: currentColor; stroke-width: 1.25; }
    #cow-diagram .cow-edge { fill: none; stroke: currentColor;
      stroke-width: 1.25; }
    #cow-diagram .cow-lbl { fill: currentColor;
      font-family: ui-monospace,SFMono-Regular,Menlo,monospace;
      font-size: 12px; text-anchor: middle; }
    #cow-diagram .cow-old { opacity: .38; }
    #cow-diagram .cow-new .cow-box { stroke: var(--cow-new);
      fill: var(--cow-new); fill-opacity: .1; stroke-width: 2; }
    #cow-diagram .cow-new .cow-edge { stroke: var(--cow-new);
      stroke-width: 2; }
    #cow-diagram .cow-new .cow-lbl { fill: var(--cow-new);
      font-weight: 600; }
    /* The old blocks on the path from the change to the root. They were
       not written by this transaction, they were replaced by it, so they
       are marked in their own colour rather than the one for new data. */
    #cow-diagram .cow-sup .cow-box { stroke: var(--cow-sup);
      stroke-width: 1.5; fill: var(--cow-sup); fill-opacity: .08; }
    #cow-diagram .cow-sup .cow-lbl { fill: currentColor; opacity: .75; }
    #cow-diagram .cow-share { stroke: var(--cow-new); stroke-width: 1.75;
      stroke-dasharray: 5 4; fill: none; }
    #cow-diagram .cow-key { fill: currentColor;
      font-family: ui-monospace,SFMono-Regular,Menlo,monospace;
      font-size: 11px; }
    /* Without JS nothing is ever given .cow-hidden, so the figure shows
       the finished state -- which is what it should say anyway. */
    #cow-diagram .cow-step { transition: opacity .5s ease,
      transform .5s ease; transform-box: fill-box;
      transform-origin: center; }
    #cow-diagram .cow-step.cow-hidden { opacity: 0;
      transform: translateY(8px) scale(.94); }
    @media (prefers-reduced-motion: reduce) {
      #cow-diagram .cow-step { transition: none; }
    }
    .cow-play { font: inherit; font-size: .85em; cursor: pointer;
      margin-top: .5em; padding: .35em .9em; border-radius: 4px;
      border: 1px solid currentColor; background: transparent;
      color: inherit; opacity: .75; }
    .cow-play:hover, .cow-play:focus-visible { opacity: 1; }
  </style>
  <defs>
    <marker id="cow-a" viewBox="0 0 10 10" refX="9" refY="5"
            markerWidth="5" markerHeight="5" orient="auto-start-reverse">
      <path d="M0 0 L10 5 L0 10 z" fill="currentColor"/>
    </marker>
    <marker id="cow-b" viewBox="0 0 10 10" refX="9" refY="5"
            markerWidth="5" markerHeight="5" orient="auto-start-reverse">
      <path d="M0 0 L10 5 L0 10 z" fill="#1f7a4d"/>
    </marker>
  </defs>
&#10;  <g class="cow-old">
    <g marker-end="url(#cow-a)">
      <path class="cow-edge" d="M210 67 V120"/>
      <path class="cow-edge" d="M195 152 L127 205"/>
      <path class="cow-edge" d="M225 152 L293 205"/>
      <path class="cow-edge" d="M104 237 L79 290"/>
      <path class="cow-edge" d="M136 237 L161 290"/>
      <path class="cow-edge" d="M284 237 L259 290"/>
      <path class="cow-edge" d="M316 237 L341 290"/>
    </g>
    <rect class="cow-box" x="160" y="35" width="100" height="32" rx="6"/>
    <rect class="cow-box" x="170" y="120" width="80" height="32" rx="6"/>
    <rect class="cow-box" x="80" y="205" width="80" height="32" rx="6"/>
    <rect class="cow-box" x="260" y="205" width="80" height="32" rx="6"/>
    <rect class="cow-box" x="40" y="290" width="70" height="30" rx="6"/>
    <rect class="cow-box" x="130" y="290" width="70" height="30" rx="6"/>
    <rect class="cow-box" x="220" y="290" width="70" height="30" rx="6"/>
    <rect class="cow-box" x="310" y="290" width="70" height="30" rx="6"/>
    <text class="cow-lbl" x="210" y="56">uberblock</text>
    <text class="cow-lbl" x="210" y="141">root</text>
    <text class="cow-lbl" x="120" y="226">ind 1</text>
    <text class="cow-lbl" x="300" y="226">ind 2</text>
    <text class="cow-lbl" x="75" y="310">D1</text>
    <text class="cow-lbl" x="165" y="310">D2</text>
    <text class="cow-lbl" x="255" y="310">D3</text>
    <text class="cow-lbl" x="345" y="310">D4</text>
  </g>
&#10;  <g class="cow-sup">
    <g class="cow-step" data-step="1">
      <rect class="cow-box" x="310" y="290" width="70" height="30" rx="6"/>
      <text class="cow-lbl" x="345" y="310">D4</text>
    </g>
    <g class="cow-step" data-step="2">
      <rect class="cow-box" x="260" y="205" width="80" height="32" rx="6"/>
      <text class="cow-lbl" x="300" y="226">ind 2</text>
    </g>
    <g class="cow-step" data-step="3">
      <rect class="cow-box" x="170" y="120" width="80" height="32" rx="6"/>
      <text class="cow-lbl" x="210" y="141">root</text>
    </g>
    <g class="cow-step" data-step="4">
      <rect class="cow-box" x="160" y="35" width="100" height="32" rx="6"/>
      <text class="cow-lbl" x="210" y="56">uberblock</text>
    </g>
  </g>
&#10;  <g class="cow-new">
    <g class="cow-step" data-step="1">
      <rect class="cow-box" x="470" y="290" width="76" height="30" rx="6"/>
      <text class="cow-lbl" x="508" y="310">D4'</text>
    </g>
    <g class="cow-step" data-step="2">
      <rect class="cow-box" x="470" y="205" width="86" height="32" rx="6"/>
      <text class="cow-lbl" x="513" y="226">ind 2'</text>
      <path class="cow-edge" d="M513 237 V284" marker-end="url(#cow-b)"/>
    </g>
    <g class="cow-step" data-step="3">
      <rect class="cow-box" x="470" y="120" width="86" height="32" rx="6"/>
      <text class="cow-lbl" x="513" y="141">root'</text>
      <path class="cow-edge" d="M513 152 V199" marker-end="url(#cow-b)"/>
    </g>
    <g class="cow-step" data-step="4">
      <rect class="cow-box" x="458" y="35" width="110" height="32" rx="6"/>
      <text class="cow-lbl" x="513" y="56">uberblock'</text>
      <path class="cow-edge" d="M513 67 V114" marker-end="url(#cow-b)"/>
    </g>
    <g class="cow-step" data-step="5">
      <path class="cow-share" d="M470 140 L166 213" marker-end="url(#cow-b)"/>
      <path class="cow-share" d="M470 225 L296 295" marker-end="url(#cow-b)"/>
    </g>
  </g>
&#10;  <g class="cow-key">
    <rect x="10" y="330" width="22" height="11" rx="3" fill="currentColor"
          fill-opacity=".05" stroke="currentColor" opacity=".38"/>
    <text x="42" y="340" opacity=".7">untouched &#8212; still whole, still
      consistent</text>
    <rect x="10" y="349" width="22" height="11" rx="3"
          fill="var(--cow-sup)" fill-opacity=".08"
          stroke="var(--cow-sup)" stroke-width="1.5"/>
    <text x="42" y="359" opacity=".85">superseded &#8212; freed, unless a
      snapshot holds it</text>
    <rect x="10" y="368" width="22" height="11" rx="3"
          fill="var(--cow-new)" fill-opacity=".1" stroke="var(--cow-new)"
          stroke-width="2"/>
    <text x="42" y="378" opacity=".85">written by this transaction</text>
    <path d="M11 391 H31" stroke="var(--cow-new)" stroke-width="1.75"
          stroke-dasharray="5 4"/>
    <text x="42" y="395" opacity=".85">shared by reference, not copied</text>
  </g>
</svg>
</div>
<button type="button" id="cow-play" class="cow-play" hidden>
  Replay the write</button>
<script>
(function () {
  var svg = document.getElementById('cow-diagram');
  var btn = document.getElementById('cow-play');
  if (!svg || !btn) { return; }
  var groups = Array.prototype.slice.call(svg.querySelectorAll('.cow-step'));
  if (!groups.length) { return; }
  var calm = window.matchMedia &&
    window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  var last = 0;
  groups.forEach(function (g) {
    last = Math.max(last, parseInt(g.getAttribute('data-step'), 10) || 0);
  });
  var timers = [];
  function play() {
    timers.forEach(clearTimeout);
    timers = [];
    groups.forEach(function (g) { g.classList.add('cow-hidden'); });
    svg.getBoundingClientRect();
    for (var s = 1; s <= last; s++) {
      (function (step) {
        timers.push(setTimeout(function () {
          groups.forEach(function (g) {
            if (parseInt(g.getAttribute('data-step'), 10) === step) {
              g.classList.remove('cow-hidden');
            }
          });
        }, 500 + (step - 1) * (calm ? 320 : 1150)));
      })(s);
    }
  }
  btn.hidden = false;
  btn.addEventListener('click', play);
  if (!calm) { play(); }
})();
</script>
</div>

In the diagram, only `D4` was modified. That forced new copies of `D4`, its parent `ind 2`, the `root` block and finally the uberblock — the *path from the changed block to the root*, and nothing else. `D1`, `D2`, `D3` and `ind 1` are referenced by the new tree, not duplicated.

Until that last step, nothing has changed: the old uberblock still describes a complete, consistent pool. The switch to the new tree is a single atomic write. This is why a ZFS pool is always consistent on disk regardless of when power is lost — there is no window in which the pool is half-updated, and so no equivalent of the RAID-5 write hole and no need for a journal replay of metadata.

The cost of a small write is therefore proportional to the *depth* of the tree, not its size — and the old tree is left whole, which is exactly what a snapshot needs.

The uberblock is not overwritten either. Each device label carries a **128 KiB uberblock ring** written round-robin, and each device carries **four copies of the label** — two at the start, two at the end — so that losing either end of a disk, or a partition table rewrite, does not lose the root of the tree. On import ZFS picks the valid uberblock with the highest transaction number.

## Transaction groups

Writes are not committed one at a time. They are batched into a **transaction group** (txg), and the whole group commits atomically or not at all.

Three transaction groups are in flight at once: one **open** and accepting new writes, one **quiescing** (closed to new writes, waiting for stragglers), and one **syncing** to disk. A group closes when `zfs_txg_timeout` elapses — 5 seconds by default — or when enough dirty data has accumulated.

The practical consequence is that an asynchronous write returns as soon as it is in memory, and reaches disk up to a few seconds later. A crash loses the groups that had not finished syncing, and the pool comes back at the last committed one. It is consistent, just slightly older.

That is unacceptable for applications that called `fsync()`, which is what the `ZFS Intent Log </Basic Concepts/Pool Structure/Caching>` exists for: it records synchronous writes immediately so they can be replayed if the system dies before the txg commits. The ZIL is never read otherwise.

## What follows from it

**Snapshots are nearly free.** The old tree is already intact and complete — a snapshot is just a reference that stops those blocks being freed. Nothing is copied. See `Snapshots, Clones and Bookmarks </Basic Concepts/Datasets/Snapshots and Clones>`.

**Clones and block cloning are cheap** for the same reason: multiple references to the same block are normal, so sharing costs a reference rather than a copy.

**Incremental replication is exact.** Because every block records the txg in which it was born, ZFS can find precisely the blocks that changed between two snapshots without scanning anything. See `Send and Receive </Basic Concepts/Operations/Send and Receive>`.

**Corruption is detectable and often repairable.** The checksum lives in the parent, so a block that comes back wrong is caught on read, and with redundancy a good copy is used and the bad one rewritten. See `Checksums </Basic Concepts/Data Storage/Checksums>` and `Scrub and Resilver </Basic Concepts/Operations/Scrub and Resilver>`.

**There is no fsck.** `fsck.zfs` exists only to satisfy the interface and does essentially nothing — its man page says so. Nothing needs to be checked for consistency at mount time, because the pool is never left inconsistent. Verifying *content* is a different job, and that is what `zpool scrub` does, online.

## The costs

Copy-on-write is not free, and its costs explain several tuning topics:

**Fragmentation.** Rewriting a file scatters its new blocks wherever there was free space, so data that was written sequentially and then modified randomly does not stay sequential. This is why ZFS is sensitive to how full a pool is: finding contiguous free space gets harder, and the allocator has to work harder. See `Workload Tuning </Performance and Tuning/Workload Tuning>`.

**Free space is needed to write at all.** Even deleting data requires allocating, which is why ZFS reserves slop space — see `Quotas and Reservations </Basic Concepts/Datasets/Quotas and Reservations>`.

**Partial writes are expensive.** Changing part of a record means reading the whole record, modifying it, and writing a new one. Matching `recordsize` to the application's I/O size is the usual remedy, and the reason databases and VM images get their own settings.

## Further reading

- [zfsconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsconcepts.7.html), [zpoolconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolconcepts.7.html)
- `Checksums </Basic Concepts/Data Storage/Checksums>`, `Snapshots, Clones and Bookmarks </Basic Concepts/Datasets/Snapshots and Clones>`
- `ZFS Transaction Delay </Performance and Tuning/ZFS Transaction Delay>`, `ZIO Scheduler </Performance and Tuning/ZIO Scheduler>`

---

<!-- source: openzfs-docs/Basic Concepts/Data Storage/Block Cloning.rst -->

# Block Cloning

Block cloning makes a shallow copy of a file, or part of one: the new file references the existing data blocks instead of copying them. A later write to either side takes a private copy of the affected block. This is what implements *reflinks*, or file-level copy-on-write.

Copying a 50 GiB file becomes near-instant and consumes no additional space, because no data is read or written — only references are created.

Block cloning requires the `block_cloning` pool feature, which becomes `active` when the first block is cloned and returns to `enabled` when the last cloned block is freed.

## How it is triggered

Unlike deduplication, cloning is never automatic — a program has to ask for it, normally via `copy_file_range(2)`. Many common tools already do:

``` bash
cp --reflink=auto bigfile copy       # GNU coreutils
cp bigfile copy                      # newer versions try this by default
```

Look for "clone", "reflink" or "dedupe" in a tool's documentation to find out whether it will attempt block cloning.

## Limitations

Blocks cannot be cloned when:

- only part of a block would be cloned — cloning works on whole blocks;
- the data has not been written to disk yet;
- the source and destination `recordsize` differ;
- the datasets do not share the same master encryption key.

ZFS does try to clone across datasets, including encrypted ones, but the OS adds its own restrictions — most versions of Linux will not allow clones across datasets at all. When cloning is not possible the copy silently falls back to reading and writing the data, so a `cp` that seems slow is usually a clone that did not happen.

## Block cloning vs deduplication

Both end up with multiple references to one block, but they are not alternatives to each other:

|  | Block cloning | Deduplication |
|----|----|----|
| Triggered by | an explicit request from a program | every write, synchronously |
| Bookkeeping | Block Reference Table (BRT), minimal overhead | dedup table (DDT) large, RAM-hungry |
| Safe to leave on | yes | only with careful sizing |
| Finds duplicates | no — only what it is told to clone | yes, anywhere in the pool |

Because the BRT's overhead is minimal, block cloning can reasonably stay enabled all the time — which is not true of `deduplication </Basic Concepts/Data Storage/Deduplication>`.

## Checking the savings

``` bash
zpool get bcloneused,bclonesaved,bcloneratio pool
zdb -T pool          # BRT statistics
```

`bcloneused` is the space occupied by cloned blocks, `bclonesaved` is what would have been needed without cloning, and `bcloneratio` expresses the same as a multiplier.

A related feature, `block_cloning_endian`, corrects an endianness problem in how BRT entries were originally stored; it activates when the first BRT ZAP is created so that existing pools stay compatible.

## Further reading

- [zfsconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsconcepts.7.html) — `Block cloning`
- [zpool-features(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpool-features.7.html) — `block_cloning`, `block_cloning_endian`
- [zpoolprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolprops.7.html) — `bcloneused`, `bclonesaved`, `bcloneratio`
- `Deduplication </Basic Concepts/Data Storage/Deduplication>`, `Snapshots, Clones and Bookmarks </Basic Concepts/Datasets/Snapshots and Clones>`

---

<!-- source: openzfs-docs/Basic Concepts/Data Storage/Checksums.rst -->

# Checksums and Their Use in ZFS

End-to-end checksums are a key feature of ZFS and an important differentiator for ZFS over other RAID implementations and filesystems. Advantages of end-to-end checksums include:

- detects data corruption upon reading from media
- blocks that are detected as corrupt are automatically repaired if possible, by using the RAID protection in suitably configured pools, or redundant copies (see the zfs `copies` property)
- periodic scrubs can check data to detect and repair latent media degradation (bit rot) and corruption from other sources
- checksums on ZFS replication streams, `zfs send` and `zfs receive`, ensure the data received is not corrupted by intervening storage or transport mechanisms

## Checksum Algorithms

The checksum algorithms in ZFS can be changed for datasets (filesystems or volumes). The checksum algorithm used for each block is stored in the block pointer (metadata). The block checksum is calculated when the block is written, so changing the algorithm only affects writes occurring after the change.

The checksum algorithm for a dataset can be changed by setting the `checksum` property:

``` bash
zfs set checksum=sha256 pool_name/dataset_name
```

<table style="width:98%;">
<colgroup>
<col style="width: 15%" />
<col style="width: 18%" />
<col style="width: 31%" />
<col style="width: 32%" />
</colgroup>
<thead>
<tr>
<th>Checksum</th>
<th>Ok for dedup and nopwrite?</th>
<th>Compatible with other ZFS implementations?</th>
<th>Notes</th>
</tr>
</thead>
<tbody>
<tr>
<td>on</td>
<td>see notes</td>
<td>yes</td>
<td><code>on</code> is a short hand for <code>fletcher4</code> for non-deduped datasets and <code>sha256</code> for deduped datasets</td>
</tr>
<tr>
<td>off</td>
<td>no</td>
<td>yes</td>
<td>Do not use <code>off</code></td>
</tr>
<tr>
<td>fletcher2</td>
<td>no</td>
<td>yes</td>
<td>Deprecated implementation of Fletcher checksum, use <code>fletcher4</code> instead</td>
</tr>
<tr>
<td>fletcher4</td>
<td>no</td>
<td>yes</td>
<td>Fletcher algorithm, also used for <code>zfs send</code> streams</td>
</tr>
<tr>
<td>sha256</td>
<td>yes</td>
<td>yes</td>
<td>Default for deduped datasets</td>
</tr>
<tr>
<td>noparity</td>
<td>no</td>
<td>yes</td>
<td>Do not use <code>noparity</code></td>
</tr>
<tr>
<td>sha512</td>
<td>yes</td>
<td>requires pool feature <code>org.illumos:sha512</code></td>
<td>salted <code>sha512</code> currently not supported for any filesystem on the boot pools</td>
</tr>
<tr>
<td>skein</td>
<td>yes</td>
<td>requires pool feature <code>org.illumos:skein</code></td>
<td>salted <code>skein</code> currently not supported for any filesystem on the boot pools</td>
</tr>
<tr>
<td>edonr</td>
<td>see notes</td>
<td>requires pool feature <code>org.illumos:edonr</code></td>
<td><p>salted <code>edonr</code> currently not supported for any filesystem on the boot pools</p>
<p>In an abundance of caution, Edon-R requires verification when used with dedup, so it will automatically use <code>verify</code>.</p></td>
</tr>
<tr>
<td>blake3</td>
<td>yes</td>
<td>requires pool feature <code>org.openzfs:blake3</code></td>
<td>salted <code>blake3</code> currently not supported for any filesystem on the boot pools</td>
</tr>
</tbody>
</table>

## Checksum Accelerators

ZFS has the ability to offload checksum operations to the Intel QuickAssist Technology (QAT) adapters.

## Checksum Microbenchmarks

Some ZFS features use microbenchmarks when the `zfs.ko` kernel module is loaded to determine the optimal algorithm for checksums. The results of the microbenchmarks are observable in the `/proc/spl/kstat/zfs` directory. The winning algorithm is reported as the "fastest" and becomes the default. The default can be overridden by setting zfs module parameters.

| Checksum | Results Filename | `zfs` module parameter |
|----|----|----|
| Fletcher4 | /proc/spl/kstat/zfs/fletcher_4_bench | zfs_fletcher_4_impl |
| all-other | /proc/spl/kstat/zfs/chksum_bench | zfs_blake3_impl, zfs_sha256_impl, zfs_sha512_impl |

## Disabling Checksums

While it may be tempting to disable checksums to improve CPU performance, it is widely considered by the ZFS community to be an extraordinarily bad idea. Don't disable checksums.

---

<!-- source: openzfs-docs/Basic Concepts/Data Storage/Compression.rst -->

# Compression

ZFS compresses transparently, per record, per dataset. On most workloads compression is a net win even on fast storage: less data written means fewer I/Os, and modern algorithms compress faster than a disk can absorb the difference.

Since OpenZFS 2.2.0 the `compression` property defaults to `on`, so new datasets are compressed unless you say otherwise. Pools and datasets created under older releases defaulted to `off` and keep that setting — check before assuming.

``` bash
zfs get -r compression pool             # what is actually set, and where from
zfs set compression=zstd pool/data
zfs set compression=off pool/incompressible
```

Changing the property affects only newly-written data. Existing blocks keep whatever they were written with; rewriting them (`zfs send | zfs recv`, a copy, or [zfs-rewrite(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-rewrite.8.html)) is what re-compresses them.

## Algorithms

`on`  
The default. Unlike every other value it is not a fixed algorithm — it is `lz4` when the `lz4_compress` feature is enabled, otherwise `lzjb`, and it may change as new algorithms are added.

`lz4`  
Very fast in both directions with a moderate ratio. The safe default for almost everything. Requires the `lz4_compress` feature.

`zstd` / `zstd-N`  
Higher ratios at higher CPU cost. `N` runs from 1 (fastest) to 19; plain `zstd` is `zstd-3`. `zstd-fast-N` maps to negative zstd levels, with `N` in 1–10, 20, 30, …, 100, 500, 1000 — higher `N` means faster and weaker. `zstd-fast` is `zstd-fast-1`.

`gzip` / `gzip-N`  
`N` from 1 to 9; plain `gzip` is `gzip-6`. Largely superseded by `zstd`, which gives similar ratios much faster.

`lzjb`  
The original algorithm, kept for compatibility.

`zle`  
Compresses runs of zeros only.

In practice: `lz4` when latency and CPU matter, `zstd` (level 3–7) when capacity matters, `off` only for data that is already compressed or encrypted.

## How much actually gets saved

Blocks are allocated in whole sectors of 2<sup>ashift</sup> bytes, and a compressed record is rounded up to a sector boundary. If compression saves less than one whole sector, the block is stored uncompressed. There is also a 12.5% minimum-saving threshold on top of the rounding.

The consequence is that small records compress poorly in accounting terms: with `recordsize=16K` and 4K sectors, a record is four sectors, so compression has to save at least 25% before any space is saved on disk. Large records give compression more room to work.

Regardless of the algorithm, any setting other than `off` detects all-zero blocks and stores them as holes.

## Checking the result

``` bash
zfs get compression,compressratio,refcompressratio pool/data
zfs list -o name,used,logicalused,compressratio -r pool
```

`compressratio` is a multiplier over the dataset's `used` space including descendants; `refcompressratio` covers only `referenced` space. Comparing `logicalused` with `used` shows the same thing in bytes.

## Interaction with other features

- Compression happens **before** encryption, so ratios are preserved on encrypted datasets. See `Native Encryption </Basic Concepts/Data Storage/Encryption>` for the CRIME-style caveat that follows from this.
- `zfs send -c` sends already-compressed blocks in their compressed form — smaller streams and less CPU on both sides. See `Send and Receive </Basic Concepts/Operations/Send and Receive>`.
- Compression interacts with `recordsize`; see `Workload Tuning </Performance and Tuning/Workload Tuning>`.

## Further reading

- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `compression`, `compressratio`, `logicalused`
- `Workload Tuning </Performance and Tuning/Workload Tuning>`

---

<!-- source: openzfs-docs/Basic Concepts/Data Storage/Deduplication.rst -->

# Deduplication

Deduplication removes redundant data at the block level: identical blocks are stored once and shared between files. It is synchronous — every write is looked up in the dedup table (DDT) before it lands.

> [!WARNING]
> Unless you have a specific reason, do not enable dedup. It is the most resource-intensive feature in ZFS, and enabling it on an improperly-sized system causes slow I/O, slow administrative operations, and in the worst case a pool that cannot be imported because the DDT does not fit in memory. Try `compression` first — see `Compression </Basic Concepts/Data Storage/Compression>`.

## The cost

Every unique block gets a DDT entry. Lookups happen on every write, and the DDT must be consulted on every free as well. Plan for at least **1.25 GiB of RAM per 1 TiB of stored data**; the real figure depends on block sizes and how much of the data is actually duplicated.

Dedup only pays off when the duplication is real and substantial — VM images from a common base, backup targets receiving many similar systems. For general file storage, compression usually gives most of the benefit at a fraction of the cost. Note also that clones and `zfs send`-based workflows already share blocks without dedup, as does block cloning (`copy_file_range`).

## Enabling it

`dedup` is a dataset property, so it can be limited to the datasets that benefit. It defaults to `off`, and changing it affects only newly-written data.

``` bash
zfs set dedup=on pool/vmimages
zfs set dedup=blake3,verify pool/vmimages
```

Values are `off`, `on`, `verify`, or an explicit checksum — `sha256`, `sha512`, `skein`, `edonr` or `blake3` — each optionally with `,verify`. The default dedup checksum is `sha256`. When dedup is enabled, this checksum overrides the `checksum` property.

`verify` makes ZFS do a byte-for-byte comparison whenever two blocks have the same signature, at the cost of a read per match. `verify` alone means `sha256,verify`, and it is mandatory with `edonr`.

## Watching the table

``` bash
zpool status -D pool
zpool get dedupratio,dedup_table_size,dedupused,dedupsaved pool
zdb -DD pool          # detailed DDT histogram
```

`dedupratio` is the ratio of storage that would be needed without dedup to what is actually used; `dedupsaved` is the same thing in bytes.

Before turning dedup on, `zdb -S pool` simulates the DDT for the data already in the pool and prints the ratio you would have gotten. If it is not comfortably above 2x, dedup is not worth it.

## Keeping the table bounded

The failure mode of dedup is an unbounded DDT. Two mechanisms address it:

**Quota.** The pool property `dedup_table_quota` caps the on-disk size of the DDT. Once reached, no new entries are added — existing entries still have their reference counts updated. The default is `auto`, which sizes the limit from a dedicated dedup vdev if one exists; `none` disables the limit. The enforced size may land slightly above or below the requested value. It applies to both legacy and fast dedup tables.

``` bash
zpool set dedup_table_quota=100G pool
```

**Pruning.** `zpool ddtprune` removes older *unique* (non-duplicate) entries to make room for newer duplicate ones, either by a target percentage of unique entries or by age in days.

``` bash
zpool ddtprune -d 30 pool     # entries older than 30 days
zpool ddtprune -p 25 pool     # 25% of unique entries
```

**Fast dedup** (the `fast_dedup` pool feature) enables the more advanced dedup table format that these mechanisms are built around. It becomes `active` when the first deduplicated block is written to a new dedup table, and returns to `enabled` once all such blocks are freed. Existing pools keep their legacy tables; a new table is created on pool creation, or when a dataset with dedup enabled starts using a new checksum.

A **dedicated dedup vdev** (`zpool add pool dedup <device>`) moves the DDT onto fast storage, which is what makes dedup practical on larger pools. It should be redundant — losing it loses the pool.

## Interaction with encryption

Dedup works on encrypted datasets, but for security a dataset deduplicates only against itself, its snapshots and its clones. It also leaks which blocks within a dataset are identical, and adds CPU cost per written block. See `Native Encryption </Basic Concepts/Data Storage/Encryption>`.

## Turning it off

Setting `dedup=off` stops new blocks from being deduplicated, but does not undo anything: existing blocks stay deduplicated and the DDT stays until they are all freed. Getting rid of it entirely means rewriting the data — for example by copying it to a fresh dataset and destroying the old one.

## Further reading

- [zfsconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsconcepts.7.html) — `Deduplication`
- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `dedup`
- [zpoolprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolprops.7.html) — `dedup_table_quota`, `dedup_table_size`, `dedupratio`
- [zpool-ddtprune(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-ddtprune.8.html)
- `Workload Tuning </Performance and Tuning/Workload Tuning>`

---

<!-- source: openzfs-docs/Basic Concepts/Data Storage/Encryption.rst -->

# Native Encryption

ZFS can encrypt datasets itself, without a separate layer such as LUKS or GELI. Encryption is a per-dataset property, so a single pool can hold both encrypted and unencrypted datasets, each encrypted dataset can have its own key, and the pool stays fully manageable — importable, scrubbable, resilverable and replicable — while the keys are not loaded.

Native encryption requires the `encryption` pool feature.

## What is and is not encrypted

Encrypted:

- file and volume data
- file attributes, ACLs and permission bits
- directory listings
- FUID mappings and `userused`/`groupused` accounting data
- the ZFS intent log (ZIL)

Not encrypted:

- dataset and snapshot names
- the dataset hierarchy
- dataset properties
- file sizes and the location of holes in files
- deduplication tables (the deduplicated data itself is encrypted)

The dividing line is per object type, and the reason the second list looks the way it does is the **block tree**. Only leaf blocks are encrypted; indirect blocks (level \> 0) are authenticated but left in the clear, carrying a MAC over the MACs below them. Block pointers therefore stay readable without keys — which is precisely what lets the pool be scrubbed, resilvered, freed and replicated with the keys unloaded, and equally what leaks how large each file is, where its holes are, and how much data a dataset holds.

This is the trade-off that keeps the pool administrable without keys. If the existence and names of your datasets, or their sizes and change patterns, are themselves sensitive, native encryption is not the right layer for that — use full-disk encryption underneath ZFS instead, or in addition.

## Creating an encrypted dataset

`encryption` and `keyformat` must be given at creation time, optionally with `keylocation` and `pbkdf2iters`. The cipher suite cannot be changed afterwards.

``` bash
# passphrase, entered interactively
zfs create -o encryption=on -o keyformat=passphrase pool/secret

# raw key from a file
dd if=/dev/urandom bs=32 count=1 of=/root/pool.key
zfs create -o encryption=on \
           -o keyformat=raw \
           -o keylocation=file:///root/pool.key \
           pool/secret
```

`encryption=on` selects the current default suite, which is `aes-256-gcm`. The suites that can be named explicitly are `aes-128-ccm`, `aes-192-ccm`, `aes-256-ccm`, `aes-128-gcm`, `aes-192-gcm` and `aes-256-gcm`. The GCM modes are generally faster on hardware with AES acceleration.

`keyformat` is one of:

`passphrase`  
8 to 512 bytes, run through PBKDF2 before use. The iteration count is set by `pbkdf2iters` — currently 350000 by default, with a minimum of 100000.

`raw`  
Exactly 32 bytes of random data, regardless of the chosen suite.

`hex`  
The same 32 bytes, written as hex.

`keylocation` is where the key is read from: `prompt` (the default — interactive), `file:///absolute/path`, or an `http://` / `https://` address, which is how a machine can fetch its key from a key server at boot.

## Encryption roots and inheritance

The dataset you supply a key for becomes an *encryption root*. Descendants inherit its key by default, so loading, unloading or changing the key at the root does the same for everything under it. The read-only `encryptionroot` property shows which root a dataset currently uses.

To break that relationship and give a child its own key, supply a `keyformat` when creating it, or run `zfs change-key` on it later. Note that:

- the child's `keyformat` may be the same as the parent's and it still becomes a separate encryption root;
- setting the `encryption` property alone does *not* create a new encryption root — it just uses a different cipher suite with the same key;
- clones always use their origin's key.

Because of that last exception, `keystatus`, `keyformat`, `keylocation` and `pbkdf2iters` do not inherit the way other ZFS properties do: their effective value comes from the encryption root.

## Loading and unloading keys

``` bash
zfs load-key pool/secret          # prompts, or reads keylocation
zfs load-key -a                   # every encryption root in every imported pool
zfs load-key -r pool              # recursively, all encryption roots below pool
zfs load-key -n pool/secret       # dry run: just verify the key is correct

zfs mount pool/secret             # loading a key does not mount

zfs unload-key pool/secret        # dataset must not be open or mounted
```

`zfs mount -l` asks for the key and mounts in one step. The `keystatus` property is `available` once the key is loaded and `unavailable` while it is not:

``` bash
zfs get -r keystatus,encryptionroot pool
```

On systems with PAM, `pam_zfs_key(8)` can load a user's key and mount their encrypted home directory at login.

## Changing the key

`zfs change-key` rewraps the master key with a new user key. It does not re-encrypt the data, so it is instantaneous regardless of dataset size. The existing key must already be loaded (or use `-l` to load it first).

``` bash
zfs change-key pool/secret
zfs change-key -o keyformat=passphrase -o pbkdf2iters=500000 pool/secret
zfs change-key -i pool/secret/child      # give up own key, inherit parent's
```

This is also the only way to change `keyformat` and `pbkdf2iters` after creation.

**Changing the key does not undo a compromise.** Newly written data keeps using the same master key as the existing data, so an attacker who obtained a user key *and* the corresponding wrapped master key can still read what is written later. The old wrapped master key is not overwritten on disk and may remain recoverable by forensic analysis for an indeterminate time.

If the master key is compromised, the correct response is to securely erase the drives, create a new pool and copy the data back. This can be approximated in place by creating new datasets, copying the data into them (for example with `zfs send | zfs recv`), and then clearing the free space with `zpool trim --secure` if the hardware supports it, or `zpool initialize` otherwise.

## Raw sends

`zfs send -w` (`--raw`) sends the data exactly as it is on disk, still encrypted. This means:

- backups can be taken without loading any keys;
- the receiving machine need not be trusted — it cannot read the data, and it cannot alter it without that being detected on the next read;
- the received dataset keeps its encryption, and its key, from the source.

``` bash
zfs send -w pool/secret@daily | ssh backup zfs receive -u tank/secret
```

A non-raw send of an encrypted dataset requires the keys to be loaded and produces a plaintext stream, which is then encrypted (or not) according to the destination's own properties. See `Send and Receive </Basic Concepts/Operations/Send and Receive>`.

## Interaction with other features

**Compression.** Encryption is applied after compression, so compression ratios are preserved. The flip side is that a dataset can be vulnerable to a CRIME-like attack if the applications accessing it let an attacker influence what gets compressed alongside secret data.

**Checksums.** For encrypted data, the usual 256-bit checksum becomes 128 bits of the chosen checksum plus 128 bits of MAC from the cipher suite. The MAC is what gives protection against *maliciously* altered data, not just accidental corruption.

**Deduplication** still works, but for security a dataset deduplicates only against itself, its snapshots and its clones. Dedup with encryption leaks which blocks within a dataset are identical, and costs extra CPU per written block.

**Embedded data.** Encrypted data cannot use the `embedded_data` feature.

**copies=3** is not available on encrypted datasets — the implementation stores encryption metadata where the third copy would go.

## Further reading

- [zfs-load-key(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-load-key.8.html) — including the full `Encryption` section
- [zfs-change-key(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-change-key.8.html), [zfs-unload-key(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-unload-key.8.html)
- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `encryption`, `keyformat`, `keylocation`, `pbkdf2iters`, `keystatus`, `encryptionroot`
- [pam_zfs_key(8)](https://openzfs.github.io/openzfs-docs/man/master/8/pam_zfs_key.8.html)

---

<!-- source: openzfs-docs/Basic Concepts/Data Storage/index.rst -->

# Data Storage

What ZFS does to a block on its way to disk — verifying it, shrinking it, sharing it, and encrypting it.

<div class="toctree" data-maxdepth="1">

Checksums Compression Deduplication Block Cloning Encryption

</div>

---

<!-- source: openzfs-docs/Basic Concepts/Datasets/ACLs.rst -->

# ACLs and Extended Attributes

ZFS supports two unrelated ACL models — NFSv4-style ACLs, which are part of ZFS itself, and POSIX ACLs, which are a Linux facility stored as extended attributes. Which one is available depends on the platform, and getting this wrong is a common source of "my permissions do not survive" surprises.

## Choosing an ACL type

The `acltype` property selects the model:

`off`  
ACLs disabled. **The default on Linux.** (`noacl` and `disabled` are accepted as aliases.)

`posix`  
POSIX ACLs, Linux-only, stored as extended attributes. (`posixacl` is an alias.) Requires a kernel built with `CONFIG_FS_POSIX_ACL`; without it, ZFS falls back to `off`.

`nfsv4`  
NFSv4-style ZFS ACLs, managed with `getfacl`/`setfacl`. **The default on FreeBSD**; not supported on Linux.

> [!WARNING]
> Setting a type the platform does not support does **not** produce an error. On Linux, `acltype=nfsv4` is handled identically to `off` — but `zfs get acltype` still reports `nfsv4`. A dataset can therefore look as though it has ACLs enabled while silently having none.

``` bash
zfs set acltype=posix pool/home        # Linux
zfs set acltype=nfsv4 pool/data        # FreeBSD
```

Because POSIX ACLs live in an extended attribute, they do not overwrite any NFSv4 ACLs that may already be set.

On Linux, remember to set `xattr=sa` alongside `acltype=posix` — see below.

## NFSv4 ACL behavior

Two properties govern how ZFS ACLs interact with the traditional Unix mode. Neither applies to POSIX ACLs.

`aclinherit` — how ACEs are inherited when files and directories are created:

`discard`  
Inherit nothing.

`noallow`  
Inherit only inheritable ACEs that specify *deny* permissions.

`restricted`  
The default. Strips `write_acl` and `write_owner` on inheritance. (`secure` is accepted as a legacy alias.)

`passthrough`  
Inherit everything unmodified. Files are then created with a mode determined by the inheritable ACEs; if none affect the mode, the application's requested mode is used.

`passthrough-x`  
Like `passthrough`, except `owner@`, `group@` and `everyone@` inherit the execute bit only if the creation mode asked for it.

`aclmode` — what `chmod(2)` does to an existing ACL:

`discard`  
The default. Deletes every ACE except those representing the requested mode.

`groupmask`  
Reduces the permissions in all ALLOW entries so they do not exceed the group permissions given to `chmod`.

`passthrough`  
Changes nothing beyond the entries needed to represent the new mode.

`restricted`  
Makes `chmod` fail on any file with a non-trivial ACL that cannot be represented as a mode.

For a Samba or NFS server where clients manage ACLs, `aclinherit=passthrough` with `aclmode=passthrough` is the combination that stops a stray `chmod` from silently discarding the ACL. The defaults (`restricted` /`discard`) favour Unix mode semantics instead.

## Extended attributes

The `xattr` property picks how extended attributes are stored:

`sa`  
System-attribute-based (`on` is an alias for it). Stored inline in the space reserved for system attributes, which significantly reduces disk I/O. Two limits apply: a single attribute may be at most **32 KiB** (`DXATTR_MAX_ENTRY_SIZE`), and all SA xattrs on one file at most **64 KiB** (`DXATTR_MAX_SA_SIZE`). Exceeding either is not an error — the attribute is transparently written as a directory-based xattr instead.

`dir`  
Directory-based: each file with xattrs gets a hidden directory holding them. No practical limit on size or count (though Linux's `getxattr(2)`/`setxattr(2)` cap a single attribute at 64K). The most compatible style, supported by every ZFS implementation.

`off`  
Disabled.

> [!NOTE]
> **The default changed.** `xattr` defaults to `sa` from OpenZFS 2.3.0 onward; on 2.2.x and earlier the default was `dir`. Datasets created under an older release keep `dir` — check with `zfs get xattr` rather than assuming.

This matters for POSIX ACLs in particular, because on Linux they *are* extended attributes: ZFS stores them under the standard names `system.posix_acl_access` and `system.posix_acl_default`, through the same code path as any other xattr. With `xattr=dir` every ACL lookup means opening and reading that hidden directory; with `xattr=sa` the ACL comes along with the dnode. That is why `xattr=sa` is the standard pairing with `acltype=posix` on Linux.

It also follows that `xattr=off` disables POSIX ACLs entirely, whatever `acltype` says.

``` bash
zfs set xattr=sa pool/home
zfs set acltype=posix pool/home
```

Note that `sa`-based xattrs are not readable by ZFS implementations that predate the feature — relevant if the pool must be importable elsewhere.

Since both properties only affect newly-written data and newly-created files, set them at dataset creation where possible:

``` bash
zfs create -o xattr=sa -o acltype=posix pool/home/alice
```

## Further reading

- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `acltype`, `aclinherit`, `aclmode`, `xattr`, `nbmand`
- `Datasets and Properties </Basic Concepts/Datasets/Datasets and Properties>`, `Sharing Datasets </Basic Concepts/Operations/Sharing>`

---

<!-- source: openzfs-docs/Basic Concepts/Datasets/Datasets and Properties.rst -->

# Datasets and Properties

A pool is a pile of space; datasets are how it is carved up. Creating a dataset is cheap and does not preallocate anything, so the usual ZFS practice is to create many of them — one per workload, per user, per application — rather than one big file system with directories.

## Dataset types

**File system**  
A POSIX file system, mounted somewhere. The default type.

**Volume (zvol)**  
A block device exported under `/dev/zvol/<pool>/<name>`. Used for virtual machine disks, iSCSI targets, swap, or file systems ZFS does not implement.

**Snapshot** and **bookmark**  
Read-only, covered in `Snapshots, Clones and Bookmarks </Basic Concepts/Datasets/Snapshots and Clones>`.

``` bash
zfs create pool/home
zfs create pool/home/alice
zfs create -V 40G pool/vm/disk0        # a zvol

zfs list                               # file systems and volumes
zfs list -t all -r pool                # everything, recursively
zfs destroy pool/home/alice
```

Datasets form a hierarchy that mirrors their names, and most properties are inherited down that hierarchy — which is the main reason to nest them deliberately.

## Properties

Everything about a dataset's behavior is a property: where it mounts, how it compresses, whether it is read-only, how much space it may use.

``` bash
zfs get all pool/home/alice
zfs get -r compression,recordsize pool
zfs get -o name,property,value,source -s local all pool/home

zfs set compression=zstd pool/home
zfs inherit compression pool/home/alice     # fall back to the parent's value
zfs inherit -S compression pool/home/alice  # revert to the received value
```

Some properties are read-only (`used`, `available`, `creation`, `compressratio`), some can only be set at creation time (`casesensitivity`, `normalization`, `encryption`, `volblocksize`), and the rest can be changed at any time. Changes to properties that affect how data is written — `recordsize`, `compression`, `checksum`, `dedup`, `copies` — apply only to newly-written blocks.

### Property sources

`zfs get` reports where each value came from:

`local`  
Set directly on this dataset.

`inherited from <dataset>`  
Set on an ancestor.

`default`  
Never set anywhere; the built-in default.

`temporary`  
Set for the current mount only, via a mount option.

`received`  
Carried in a `zfs receive` stream.

`none`  
Read-only property with no source.

This is the first thing to check when a dataset does not behave as expected — a value inherited from three levels up is easy to miss.

## Properties worth knowing

**Layout and mounting**

`mountpoint`  
Where the file system mounts. `legacy` hands control to `/etc/fstab` or `mount`; `none` means it is not mounted. Inherited children extend the parent's path automatically.

`canmount`  
`on`, `off` or `noauto`. `off` makes a dataset a pure property-inheritance container that is never mounted, while still having an inheritable `mountpoint`. `noauto` means it mounts only when asked explicitly — the basis of boot environments.

`readonly`  
Blocks writes to the dataset. Standard on replication targets.

**Data layout**

`recordsize`  
The maximum block size for a file system. Default 128 KiB; matching it to the application's I/O size matters for databases and VM images.

`volblocksize`  
The fixed block size of a zvol. Set at creation only.

`compression`, `checksum`, `dedup`, `copies`  
See `Compression </Basic Concepts/Data Storage/Compression>`, `Checksums </Basic Concepts/Data Storage/Checksums>` and `Deduplication </Basic Concepts/Data Storage/Deduplication>`.

**Behavior**

`atime` / `relatime`  
Access-time updates. `atime=off` removes a write for every read; `relatime=on` is the usual compromise.

`sync`  
`standard`, `always`, or `disabled`. `disabled` ignores fsync — it does not corrupt the pool, but it does lose recently written data on a crash.

`exec`, `setuid`, `devices`  
The usual mount-option semantics, as properties.

`sharenfs`, `sharesmb`  
Export the dataset; see `Sharing datasets </Basic Concepts/Operations/Sharing>`.

`quota`, `refquota`, `reservation`, `refreservation`  
See `Quotas and Reservations </Basic Concepts/Datasets/Quotas and Reservations>`.

**Space accounting**

`used`  
Space charged to this dataset and its descendants.

`referenced`  
Space reachable from this dataset alone — what a snapshot of it would reference.

`available`  
Space still usable, after quotas and reservations.

`logicalused` / `logicalreferenced`  
The same before compression.

`usedby*`  
`usedbydataset`, `usedbysnapshots`, `usedbychildren` and `usedbyrefreservation` break `used` down — the fastest way to find where space went.

``` bash
zfs list -o name,used,usedbydataset,usedbysnapshots,usedbychildren -r pool
```

## User properties

Arbitrary properties can be attached to datasets for use by tooling. They have no effect on ZFS itself. A user property name must contain a colon, which is what distinguishes it from a native one; the convention is `module:property`, with the module part typically a reversed domain name.

``` bash
zfs set com.example:backup=daily pool/home
zfs get -r -o name,value com.example:backup pool
```

Because they inherit like native properties, user properties are a convenient way to drive snapshot and replication policy from the dataset tree itself.

## Further reading

- [zfsconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsconcepts.7.html)
- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — the complete property reference
- [zfs-create(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-create.8.html), [zfs-get(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-get.8.html), [zfs-set(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-set.8.html), [zfs-inherit(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-inherit.8.html)
- `Workload Tuning </Performance and Tuning/Workload Tuning>`

---

<!-- source: openzfs-docs/Basic Concepts/Datasets/Quotas and Reservations.rst -->

# Quotas and Reservations

Datasets share the pool's free space, so by default any one of them can fill it. Quotas cap what a dataset may consume; reservations guarantee what it may always claim. Both are properties, both are inherited-by-position rather than by value, and both come in two flavours: with descendants and snapshots (`quota`, `reservation`) or without (`refquota`, `refreservation`).

## Quotas

`quota`  
Hard limit on the space used by the dataset **and all its descendants, including snapshots**.

`refquota`  
Hard limit on the dataset's own `referenced` space — descendants and snapshots do not count.

``` bash
zfs set quota=100G pool/home/alice
zfs set refquota=80G pool/home/alice
zfs get quota,refquota,used,referenced,available pool/home/alice
```

A quota set on a descendant does not override an ancestor's — it adds another limit, and the tightest one wins. Quotas cannot be set on volumes: `volsize` already acts as an implicit quota.

The practical difference matters. Under a plain `quota`, snapshots eat the user's allowance, so an automatic snapshot schedule can make writes fail even though the user deleted files. Under `refquota` the user sees a stable limit and snapshot growth is charged to the parent instead. A common pattern is `refquota` for the user-visible limit plus `quota` on the parent dataset to bound the total.

## Reservations

`reservation`  
Minimum space guaranteed to the dataset and its descendants.

`refreservation`  
Minimum space guaranteed to the dataset alone.

While usage is below the reservation, the dataset is accounted as if it were using the full reserved amount. That space is charged to the parent's `used` and counts against the parent's quotas and reservations — which is exactly what makes it a guarantee: nothing else in the pool can allocate it.

``` bash
zfs set reservation=50G pool/critical
zfs set refreservation=none pool/vm/disk0
```

With `refreservation` set, a snapshot can only be taken if there is enough free pool space outside the reservation for the dataset's current `referenced` bytes.

`refreservation=auto` applies to volumes only: it thick-provisions the zvol, reserving enough space for the whole `volsize` plus metadata. Setting it to `none` makes the volume sparse — faster to create and thin, but writes can fail with `ENOSPC` when the pool fills.

## User, group and project quotas

Within a single dataset, space can also be limited per user, per group, or per project:

``` bash
zfs set userquota@alice=10G pool/home
zfs set groupquota@staff=200G pool/home
zfs set projectquota@42=50G pool/data

zfs userspace pool/home
zfs groupspace pool/home
```

`defaultuserquota`, `defaultgroupquota` and `defaultprojectquota` set a fallback applied to everyone without a specific quota (`0` disables them). The `*objquota@` variants limit the *number of objects* rather than bytes.

Enforcement is asynchronous: a user can exceed their quota by a little before writes start failing with `EDQUOT`.

## Limiting counts, not space

`filesystem_limit` and `snapshot_limit` cap how many datasets or snapshots may exist below a point in the tree. Like quotas, a descendant's limit adds to an ancestor's rather than replacing it, and the limit is not enforced against a user who is permitted to change it. `filesystem_limit` requires the `filesystem_limits` pool feature.

``` bash
zfs set snapshot_limit=200 pool/home
zfs get filesystem_count,snapshot_count pool/home
```

## Slop space

You do not need to reserve emergency space by hand — ZFS already does it. The last `1/2^spa_slop_shift` of the pool, 3.2% by default, is held back and cannot be consumed by normal writes. Once free space drops below it, ordinary operations such as `write` and `create` return `ENOSPC`.

The point of the reserve is that recovery still works:

- file removal and most administrative actions may use **half** the slop space;
- operations that are almost certain to free space, such as `zfs destroy`, may use up to **three quarters** of it;
- a small set of internal operations is always permitted regardless of free space — these are what can, in principle, run a pool genuinely full and leave it permanently read-only.

On very small pools the reserve is raised to at least 128 MiB, and on very large ones it is capped at 128 GiB, but it is never more than half the pool.

`spa_slop_shift` can be raised to claw back some of that space on large pools — 6 gives 1.6%, 7 gives 0.8% — at the cost of a thinner margin for recovery. See `Module Parameters </Performance and Tuning/Module Parameters>` and `Workload Tuning </Performance and Tuning/Workload Tuning>`, which recommends keeping free space above 10% for allocation performance — a separate concern from the slop reserve, and the one that usually bites first.

## Further reading

- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `quota`, `refquota`, `reservation`, `refreservation`, `userquota@`, `filesystem_limit`, `snapshot_limit`
- [zfs-userspace(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-userspace.8.html), [zfs-project(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-project.8.html)
- `Datasets and Properties </Basic Concepts/Datasets/Datasets and Properties>`

---

<!-- source: openzfs-docs/Basic Concepts/Datasets/Snapshots and Clones.rst -->

# Snapshots, Clones and Bookmarks

Because ZFS never modifies a block in place, keeping an old version of a dataset costs nothing more than a reference to the blocks that were live at that moment. Snapshots, clones and bookmarks are all built on that.

## Snapshots

A snapshot is a read-only copy of a file system or volume at a point in time. Creating one is nearly instantaneous and initially consumes no additional space; it starts to account for space as the live dataset diverges and blocks only the snapshot references can no longer be freed.

Snapshots are atomic — they include every system call that completed before that point in time. Snapshots created recursively with `-r` are all taken at the same instant, which makes a recursive snapshot usable as one consistent image across several datasets.

``` bash
# snapshot a single dataset
zfs snapshot pool/home/user@monday

# snapshot a dataset and all of its descendants, atomically
zfs snapshot -r pool/home@monday

# list snapshots (they are hidden from plain "zfs list" by default)
zfs list -t snapshot -r pool/home
```

`zfs list` omits snapshots unless `-t snapshot` is given; the pool property `listsnapshots` (default `off`) changes that default for a whole pool.

### Accessing snapshot contents

File system snapshots are reachable through the `.zfs/snapshot` directory in the root of the file system, without being mounted explicitly — they are mounted on demand and unmounted again after a while. This makes restoring a single file a plain `cp`:

``` bash
cp /home/user/.zfs/snapshot/monday/notes.txt /home/user/notes.txt
```

The `snapdir` property controls whether the `.zfs` directory is `disabled`, `hidden` (the default — it exists but does not show up in `ls`) or `visible`.

For volumes there is no directory to browse. Snapshot device nodes appear under `/dev/zvol/<pool>` when the volume's `snapdev` property is set to `visible`; the default is `hidden`.

### Rolling back

`zfs rollback` discards everything written since the snapshot and returns the dataset to that state. By default it refuses to roll back to anything but the most recent snapshot:

``` bash
zfs rollback pool/home/user@monday          # only if it is the newest snapshot
zfs rollback -r pool/home/user@monday       # also destroy newer snapshots and bookmarks
zfs rollback -R pool/home/user@monday       # additionally destroy clones of those snapshots
```

`-r` and `-R` do not recurse into child datasets: only direct snapshots of the named file system are destroyed. Rolling a recursive snapshot back completely means rolling back each child dataset individually.

The file system must be unmounted (or unmountable) for a rollback; `-f` used together with `-R` forces the unmount of clones that are about to be destroyed.

### Space accounting

Two properties answer most "why is my pool full" questions:

- `used` on a snapshot is the space that would be freed if *that snapshot alone* were destroyed — blocks referenced by no other snapshot and not by the live dataset.
- `usedbysnapshots` on a dataset is the space that would be freed if *all* of its snapshots were destroyed. It is not the sum of the snapshots' `used` values, because space can be shared between several snapshots.

``` bash
zfs list -o name,used,referenced,usedbysnapshots pool/home/user
zfs list -t snapshot -o name,used,referenced,written -r pool/home/user
```

`referenced` is how much data the snapshot (or dataset) can see, and `written` is how much data changed since the previous snapshot — useful for sizing incremental replication.

A single old snapshot can pin an arbitrary amount of space: if a large file was deleted after the snapshot was taken, the space stays allocated until the snapshot goes away.

### Holds and deferred destruction

A hold is a named reference that prevents a snapshot from being destroyed. Replication tools use holds so that the snapshot a stream is based on cannot disappear mid-transfer.

``` bash
zfs hold keep pool/home/user@monday
zfs holds pool/home/user@monday
zfs release keep pool/home/user@monday
```

While a hold exists, `zfs destroy` on that snapshot fails with `EBUSY`. `zfs destroy -d` marks such a snapshot for deferred destruction instead of failing: it disappears automatically once the last hold is released and it has no clones.

### Comparing snapshots

`zfs diff` reports what changed between a snapshot and a later snapshot (or the live file system):

``` bash
zfs diff pool/home/user@monday pool/home/user@tuesday
zfs diff pool/home/user@monday
```

### Limiting snapshot counts

`snapshot_limit` caps the number of snapshots that may exist on a dataset and its descendants, and `snapshot_count` reports the current number. A limit set on a descendant does not override an ancestor's limit — it adds to it. The limit is not enforced against a user who is allowed to change it.

The `snapshots_changed` property records when a snapshot of the dataset was last created or destroyed, which lets monitoring and backup tooling skip datasets that cannot have changed without walking the whole snapshot list.

### Taking them on a schedule

ZFS creates snapshots but does not schedule or expire them. Something has to decide when to take one and when to destroy it, or a pool quietly fills with years of hourlies.

A timer calling `zfs snapshot -r` and a second one destroying anything older than *N* is enough for simple cases. Beyond that, third-party tools handle retention policies, and the same ones usually handle replication — `sanoid`/`syncoid`, `zrepl` and `zfstools` are among the established ones. None are part of OpenZFS, so treat them as you would any other dependency holding your backups.

Some tools key off the `com.sun:auto-snapshot` user property to decide which datasets to include, which is why it appears in examples such as the swap zvol in `ZVOLs </Basic Concepts/Datasets/ZVOLs>`.

See `Send and Receive </Basic Concepts/Operations/Send and Receive>` for the replication side.

## Clones

A clone is a *writable* dataset whose initial contents are those of a snapshot. Like a snapshot it is created almost instantly and initially consumes no extra space; it then diverges from its origin as it is written to.

``` bash
zfs snapshot pool/vm/base@golden
zfs clone pool/vm/base@golden pool/vm/guest1
zfs clone pool/vm/base@golden pool/vm/guest2
```

Clones can only be created from a snapshot, and they create a dependency: the origin snapshot cannot be destroyed while a clone of it exists. The clone's `origin` property names the snapshot it came from, and `zfs destroy` lists such dependencies when it refuses to remove a snapshot.

### Promoting a clone

`zfs promote` reverses the parent/child relationship: the clone becomes the dataset that owns the shared snapshots, and the former origin becomes a clone of it. That is what makes it possible to retire the original dataset:

``` bash
zfs promote pool/vm/guest1
zfs destroy -r pool/vm/base       # now possible
```

Typical uses of clones are virtual machine images from a common golden image, throwaway copies of a production dataset for testing, and recovering from a mistake without discarding the newer data a rollback would delete.

## Bookmarks

A bookmark is a read-only marker for the point in time a snapshot was taken. It is even cheaper than a snapshot — it consumes no additional space at all — but it also holds on to no data: it cannot be browsed, mounted, cloned or rolled back to.

``` bash
zfs bookmark pool/home/user@monday pool/home/user#monday
zfs list -t bookmark -r pool/home/user
```

The point of a bookmark is incremental replication. To send an incremental stream, the sending side normally has to keep the previous snapshot around. If it keeps a bookmark instead, the snapshot itself — and the space it pins — can be destroyed, and `zfs send -i` can still produce the incremental stream:

``` bash
zfs send -i pool/home/user#monday pool/home/user@tuesday | ...
```

A bookmark is initially tied to a snapshot, but it survives the destruction of that snapshot. See `Send and Receive </Basic Concepts/Operations/Send and Receive>` for how they fit into a replication workflow.

## Further reading

- [zfsconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsconcepts.7.html)
- [zfs-snapshot(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-snapshot.8.html), [zfs-rollback(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-rollback.8.html), [zfs-destroy(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-destroy.8.html)
- [zfs-clone(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-clone.8.html), [zfs-promote(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-promote.8.html)
- [zfs-bookmark(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-bookmark.8.html)
- [zfs-hold(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-hold.8.html), [zfs-diff(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-diff.8.html)

---

<!-- source: openzfs-docs/Basic Concepts/Datasets/ZVOLs.rst -->

# ZVOLs

A zvol is a dataset exported as a block device instead of a file system. It gets everything else a dataset gets — checksums, compression, snapshots, clones, replication, encryption — while presenting a raw device to whatever consumes it: a virtual machine disk, an iSCSI LUN, a file system ZFS does not implement, or swap.

``` bash
zfs create -V 40G pool/vm/disk0
ls -l /dev/zvol/pool/vm/disk0
```

## Sizing: `volsize` and `volblocksize`

`volsize`  
The logical size of the device. It must be a multiple of `volblocksize` and cannot be zero. It can be changed later, but shrinking it is as dangerous as shrinking any block device under a live file system.

`volblocksize`  
The fixed block size. **Set at creation only** — there is no changing it afterwards short of recreating the volume and copying the data. Valid values are powers of two from 512 B to 16 MiB; the default is 16 KiB.

Unlike a file system's `recordsize`, which is a maximum that ZFS varies per file, `volblocksize` is fixed for every block in the volume. That makes it the single most consequential zvol decision.

The guiding rule is to match the consumer's I/O size:

- too **small**, and each guest I/O costs more metadata, and RAIDZ space efficiency collapses — small blocks on RAIDZ approach mirror-level overhead (see `RAIDZ </Basic Concepts/Pool Structure/RAIDZ>`);
- too **large**, and every small write becomes a read-modify-write of the whole block, and compression works on data the guest did not change.

For a guest file system using 4 KiB blocks, values between 8 KiB and 64 KiB are the usual range; the default 16 KiB is a reasonable starting point. See `Workload Tuning </Performance and Tuning/Workload Tuning>` for per-workload advice.

## Sparse versus thick

By default, creating a volume also establishes a `refreservation` equal to its size, so the space is guaranteed up front. The reservation is kept equal to the logical size deliberately: without it the volume can run out of space mid-write, which most consumers handle badly.

`zfs create -s` creates a **sparse** volume with no reservation:

``` bash
zfs create -s -V 100G pool/vm/thin      # sparse
zfs create -V 100G pool/vm/thick        # reserved

zfs set refreservation=auto pool/vm/thin   # make it thick afterwards
zfs set refreservation=none pool/vm/thick  # make it sparse afterwards
```

`refreservation=auto` is supported only on volumes and reserves enough for the whole `volsize` plus metadata.

Sparse volumes let you overcommit, at the price that a write can fail with `ENOSPC` when the pool fills — and the guest will see that as a hardware error, not as a full disk. Overcommitting means you must monitor pool space.

Note also that snapshots of a thick volume need room for the reservation, so `volsize` is not the whole cost. See `Quotas and Reservations </Basic Concepts/Datasets/Quotas and Reservations>`.

## How the device appears

`volmode` controls what the OS sees:

`full` (alias `geom`)  
A complete block device, partitions scanned and exposed.

`dev`  
The device without its partitions. Usually what you want for a VM disk or a LUN — the host has no business scanning the guest's partition table.

`none`  
Not exposed outside ZFS at all. Still snapshottable, clonable and replicable, which suits a pure backup target.

`default`  
Follow the system-wide `zvol_volmode` tunable.

Snapshot devices appear under `/dev/zvol/<pool>` only when `snapdev` is `visible`; the default is `hidden`. There is no `.zfs/snapshot` directory for volumes — to reach the contents of a volume snapshot, clone it and mount the clone.

## Reservations, snapshots and space

A zvol's `used` can exceed what the guest believes it is using, sometimes dramatically. The reason is that ZFS has no way to know a block has been freed inside the guest's file system unless it is told: file systems tend to allocate into fresh blocks rather than reuse freed ones, so over time ZFS ends up referencing every block the guest ever touched.

The fix is discard/TRIM from the consumer:

- mount the guest file system with `discard`, or run `fstrim` periodically;
- issue the trim **before** taking a snapshot, or the snapshot pins blocks the guest already considers free.

See `TRIM </Basic Concepts/Operations/TRIM>` and the `FAQ </Project and Community/FAQ>` entry on zvol space usage.

## Swap on a zvol

Possible, but it needs care, and on Linux it can still deadlock under memory pressure — see [issue \#7734](https://github.com/openzfs/zfs/issues/7734). If you do it:

``` bash
zfs create -V 4G -b $(getconf PAGESIZE) \
    -o logbias=throughput -o sync=always \
    -o primarycache=metadata \
    -o com.sun:auto-snapshot=false rpool/swap
```

Match `volblocksize` to the page size, keep swap data out of the ARC, and never snapshot a swap device.

## Further reading

- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `volsize`, `volblocksize`, `volmode`, `refreservation`, `snapdev`
- [zfs-create(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-create.8.html)
- `Datasets and Properties </Basic Concepts/Datasets/Datasets and Properties>`, `Sharing Datasets </Basic Concepts/Operations/Sharing>`
- `Workload Tuning </Performance and Tuning/Workload Tuning>` — virtual machine and database sections

---

<!-- source: openzfs-docs/Basic Concepts/Datasets/index.rst -->

# Datasets

Datasets are how pool space is carved up and administered: their properties, their point-in-time copies, and the limits placed on them.

<div class="toctree" data-maxdepth="1">

Datasets and Properties ZVOLs Snapshots and Clones Quotas and Reservations ACLs

</div>

---

<!-- source: openzfs-docs/Basic Concepts/Operations/Boot Process.rst -->

# Pools at Boot

Nothing about a ZFS pool is described in `/etc/fstab` by default. Pools are discovered, imported, mounted and shared by ZFS itself, which is convenient until something does not come up and there is no fstab line to look at. This page covers what happens between power-on and a mounted dataset.

## The order of events

1.  **Pools are imported.** Either from the cache file, or by scanning devices.
2.  **Datasets are mounted**, in mountpoint order, by `zfs mount -a` or by generated systemd mount units.
3.  **Shares are published** by `zfs share -a` — see `Sharing Datasets </Basic Concepts/Operations/Sharing>`.
4.  **zvols appear** under `/dev/zvol`; anything waiting on them has to wait for that.
5.  **zed starts**, so events from this point on are acted upon.

A root-on-ZFS system does step 1 earlier and differently: the root pool is imported from the initramfs (Linux) or by the loader (FreeBSD) before the real root can be mounted at all. The `Root on ZFS guides </Getting Started/index>` cover that case.

## The cache file

`/etc/zfs/zpool.cache` records which pools were imported, so the system can bring them back without scanning every block device. **Every pool listed there is imported automatically at boot.**

The pool property `cachefile` controls this:

- the default (empty string) uses the standard location;
- `none` means the pool is never cached — it will *not* come back automatically, which is what you want for removable media, clustering and failover;
- an explicit path caches it elsewhere, to be imported later with `zpool import -c <path>`.

``` bash
zpool get cachefile pool
zpool set cachefile=none pool          # stop importing it at boot
zpool set cachefile= pool              # back to the default
```

The file is a binary nvlist; `zdb` with no arguments prints its contents. If it is stale or missing, a pool can still be found by scanning (`zpool import -d`), which is what the `zfs-import-scan` path does.

Two common surprises: a pool you imported once keeps coming back after reboot because it is in the cache, and a pool imported with `-R` (which sets `cachefile=none`) does *not* come back, by design. See `Troubleshooting </Basic Concepts/Operations/Troubleshooting>`.

## hostid and importing on the wrong machine

A pool records the `hostid` of the system that imported it. If another system sees a pool that a different host still has imported, it refuses to import it — this is the "pool was last accessed by another system" message, and `-f` overrides it.

That guard is advisory. It compares a recorded id; it does not check whether the other host is still writing. Forcing an import of a pool that is genuinely active elsewhere will corrupt it.

On Linux the id comes from `/etc/hostid`; generate one with `zgenhostid` if it is missing. A missing or duplicated hostid is a classic cause of pools that either refuse to import after a hostname change or fail to protect themselves in a cluster.

For shared storage where two hosts really can reach the same devices, the `multihost` pool property turns the advisory check into an active one: hosts write periodic heartbeats, and an import is refused — *even with* `-f` — while the pool looks alive. Each host must have a unique hostid for it to work.

``` bash
zgenhostid                       # if /etc/hostid is missing
zpool set multihost=on pool
```

Note what `multihost` does not do: it protects the pool at import time, not individual devices from being claimed by two different pools.

## systemd

On Linux the sequence is a set of units, and knowing their names is most of the battle:

`zfs-import-cache.service`  
Imports the pools listed in `zpool.cache`.

`zfs-import-scan.service`  
Imports by scanning devices instead. Normally the alternative to the cache service, not a companion to it.

`zfs-import.target`  
Reached once importing is done; things needing pools order after it.

`zfs-mount.service`  
Runs `zfs mount -a`.

`zfs-share.service`  
Runs `zfs share -a`.

`zfs-volume-wait.service` / `zfs-volumes.target`  
Waits until zvol device nodes exist.

`zfs-zed.service`  
The event daemon.

`zfs.target`  
The aggregate; enable or disable ZFS at boot here.

``` bash
systemctl list-units 'zfs*'
systemctl status zfs-import-cache.service
journalctl -u zfs-import-cache.service -b
```

There are also the periodic maintenance timers — `zfs-scrub-weekly@<pool>.timer`, `zfs-scrub-monthly@<pool>.timer` and the matching `zfs-trim-*` ones. See `Scrub and Resilver </Basic Concepts/Operations/Scrub and Resilver>` and `TRIM </Basic Concepts/Operations/TRIM>`.

### `zfs-mount-generator`

Mounting everything with one `zfs mount -a` late in boot means systemd knows nothing about the individual mounts, so units that need a particular dataset cannot order themselves against it.

`zfs-mount-generator` solves that by generating a native `.mount` unit per dataset at generator time, from a cached list of dataset properties. Datasets with `mountpoint=legacy` or `none` are skipped, as are those with `canmount=off`.

This is what to reach for when a service starts before its data is mounted. It also lets an encrypted dataset's key be requested through the normal systemd credential machinery rather than blocking a shell — see `Native Encryption </Basic Concepts/Data Storage/Encryption>`.

## FreeBSD

The cache file lives at `/boot/zfs/zpool.cache`. Pools are imported by the `zfs` rc script, enabled with `zfs_enable="YES"` in `/etc/rc.conf`, and the loader imports the root pool before the kernel starts. The concepts — cache file, hostid, mount then share — are the same.

## Further reading

- [zpoolprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolprops.7.html) — `cachefile`, `multihost`
- [zfs-mount-generator(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-mount-generator.8.html), [zgenhostid(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zgenhostid.8.html)
- [zpool-import(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-import.8.html)
- `Troubleshooting </Basic Concepts/Operations/Troubleshooting>`, `Root on ZFS guides </Getting Started/index>`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/Delegated Administration.rst -->

# Delegated Administration

`zfs allow` lets non-privileged users run ZFS operations on specific datasets — take their own snapshots, set their own properties, receive their own replication streams — without handing out root.

Delegation is controlled by the pool property `delegation`, which is `on` by default:

``` bash
zpool get delegation pool
```

## Granting and revoking

``` bash
zfs allow alice snapshot,destroy,mount pool/home/alice
zfs allow -g devs create,mount,snapshot pool/scratch
zfs allow pool/home/alice              # show what is delegated
zfs unallow alice snapshot pool/home/alice
```

Who:

- a bare name is interpreted as `everyone`, then a user, then a group — use `-u` or `-g` to be explicit;
- `-e` (or the literal `everyone`) grants to all users.

Where:

- `-l` — this dataset only ("locally");
- `-d` — descendants only;
- neither or both — the dataset and all its descendants (the default).

`zfs unallow` takes the same selectors, plus `-r` to remove the delegation recursively.

## What can be delegated

Permission names are just ZFS subcommand and property names: `snapshot`, `clone`, `send`, `receive`, `rollback`, `destroy`, `hold`, `load-key`, `compression`, `quota`, `recordsize`, and so on. `zfs allow` with no arguments on a dataset prints the current grants.

Several permissions imply others, and this is the usual source of confusion:

- `create` also needs `mount` (and `refreservation` for non-sparse volumes);
- `destroy`, `rollback` and `snapshot` also need `mount`;
- `clone` needs `create` plus `mount` in the origin file system;
- `rename` needs `mount` and `create` in the new parent;
- `receive` needs `mount` and `create`, and is what allows `zfs receive -F` — use `receive:append` for a receive permission that cannot force a rollback;
- `allow` lets a user delegate onward, but only permissions they hold themselves.

Narrower send variants exist for encrypted data: `send:raw` permits only raw streams, and `send:encrypted` permits raw streams of encrypted datasets only — both prevent an encrypted dataset from being sent in decrypted form. See `Native Encryption </Basic Concepts/Data Storage/Encryption>`.

> [!NOTE]
> On Linux the `mount`, `unmount`, `mountpoint`, `canmount`, `rename` and `share` permissions cannot be delegated, because `mount(8)` restricts changes to the global namespace to root. Since `create`, `destroy`, `snapshot` and friends require `mount`, a fully self-service setup on Linux still needs help from root or from a setuid helper.

## Permission sets

A named set groups permissions so they can be granted as a unit and changed later in one place. Set names begin with `@`.

``` bash
zfs allow -s @backup send,snapshot,hold,destroy pool/data
zfs allow backupuser @backup pool/data
zfs unallow -s @backup pool/data
```

## Create-time permissions

`zfs allow -c` sets create-time permissions: they are granted locally to whoever creates a new descendant file system. This is how a user who is allowed to create datasets automatically becomes able to administer the ones they created.

``` bash
zfs allow -c snapshot,destroy,mount pool/scratch
```

## Further reading

- [zfs-allow(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-allow.8.html) — the full permission table
- [zfs-unallow(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-unallow.8.html)
- [zpoolprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolprops.7.html) — `delegation`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/Scrub and Resilver.rst -->

# Scrub and Resilver

ZFS checksums every block, so it knows when data is wrong instead of guessing. Scrub and resilver are the two background operations that act on that knowledge: a scrub verifies everything, a resilver rebuilds what is known to be missing.

## Self-healing

Every read verifies the block's checksum. On a mismatch, a pool with redundancy — mirror, raidz, draid, or `copies>1` — fetches a good copy, returns it to the application, and rewrites the bad one. The error is counted in `zpool status` even though nothing was lost.

Without redundancy, ZFS can still detect the corruption and report exactly which file is affected, but it cannot repair it. This is the whole argument for redundant pools: checksums without a second copy only tell you what you have already lost.

## Scrub

A scrub walks all data in the pool and verifies each block's checksum, repairing damage where redundancy allows. It is how latent corruption — bit rot on media that nothing has read for a year — gets found while it is still repairable.

``` bash
zpool scrub pool
zpool scrub -p pool          # pause
zpool scrub -s pool          # stop
zpool scrub -w pool          # wait for completion before returning
zpool status -v pool
```

A paused scrub stays paused across export and import, and resumes from its last on-disk checkpoint when `zpool scrub` is issued again.

Useful variants:

`-t` (thorough)  
Also decrypt and decompress each block, catching the rare corruption where the checksum matches but decryption or decompression fails. Encrypted datasets need their keys loaded; blocks whose keys are unavailable fall back to a normal scrub.

`-e` (error scrub)  
Scrub only files already reported as damaged by `zpool status -v`. The pool must have been scrubbed once with the `head_errlog` feature enabled.

`-C`  
Continue from the last saved txg (the `last_scrubbed_txg` pool property) instead of starting over.

`-S date` / `-E date`  
Scrub only blocks created in a date range, in `"YYYY-MM-DD HH:MM"` format.

Notes:

- Scrubs are I/O-intensive; only one scrub or resilver runs at a time, and a scrub cannot start while a resilver is in progress.
- A scrub runs in two phases — metadata scanning, which sorts blocks into large sequential ranges, then the actual block reads.
- On a live pool, progress can exceed 100% because data keeps changing; no completion estimate is given during that period.
- Encryption keys are not needed for ordinary checksum verification, but without them an unrepairable error cannot be attributed to a file name in `zpool status -v`.

How often? Monthly is a common baseline for consumer disks, quarterly for enterprise ones. Most distributions ship a systemd timer or cron job for it — check before adding your own.

## Resilver

A resilver is the same machinery restricted to data ZFS knows to be out of date: after attaching a device to a mirror, replacing a failed one, or bringing a device back online after an outage.

``` bash
zpool replace pool /dev/old /dev/new
zpool attach pool /dev/existing /dev/new
zpool status pool
zpool resilver pool          # restart a running resilver from the beginning
```

`zpool resilver` restarts a resilver from the beginning and picks up any drives scheduled for a deferred resilver; that requires the `resilver_defer` pool feature.

### Sequential reconstruction

`zpool replace -s` and `zpool attach -s` rebuild the new device sequentially rather than by walking the block tree. This restores redundancy much faster, but checksums are not verified during the rebuild — so a scrub is started automatically when it finishes. Sequential reconstruction is not supported for raidz.

## Reading `zpool status`

The per-device error counters mean different things:

`READ` / `WRITE`  
I/O errors reported by the device itself.

`CKSUM`  
The device returned data that did not match its checksum — silent corruption. Non-zero CKSUM on an otherwise healthy disk usually points at cabling, a controller, or memory rather than the disk.

`zpool status -v` lists files with unrepairable errors. `zpool clear` resets the counters once the underlying cause is dealt with — it does not fix anything by itself.

Persistent errors on a file mean the data is gone: restore that file from a backup or a snapshot. See `Troubleshooting </Basic Concepts/Operations/Troubleshooting>`.

## Further reading

- [zpool-scrub(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-scrub.8.html), [zpool-resilver(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-resilver.8.html)
- [zpool-replace(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-replace.8.html), [zpool-attach(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-attach.8.html), [zpool-status(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-status.8.html)
- `Checksums </Basic Concepts/Data Storage/Checksums>`, `VDEVs </Basic Concepts/Pool Structure/VDEVs>`, `Troubleshooting </Basic Concepts/Operations/Troubleshooting>`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/Send and Receive.rst -->

# Send and Receive

`zfs send` serialises a snapshot into a byte stream, and `zfs receive` turns that stream back into a dataset. Together they are ZFS' native replication and backup mechanism.

Because the stream is produced from ZFS' own block-level bookkeeping, an incremental send has to read only the blocks that actually changed between two snapshots — it never walks the directory tree looking for modified files. That makes replication cost proportional to the amount of changed data rather than to the size of the dataset, which is the main reason to prefer it over file-based tools such as `rsync` on ZFS.

Streams are checksummed, so corruption introduced by the network or by intermediate storage is detected on receive.

## A full stream

Everything starts from a snapshot:

``` bash
zfs snapshot pool/data@2026-07-21
zfs send pool/data@2026-07-21 | ssh backup zfs receive tank/data
```

The receiving side creates `tank/data` along with the snapshot `tank/data@2026-07-21`. The target dataset must not already exist unless you are receiving an incremental stream into it.

Streams are just bytes, so they can also be stored in a file or piped through anything:

``` bash
zfs send pool/data@2026-07-21 | zstd -3 > /mnt/usb/data-full.zfs.zst
```

Storing streams in files is fine for transport, but it is a poor archive format: a single damaged byte can render the whole stream unreceivable, whereas a received dataset is checksummed, scrubable and repairable. Prefer receiving into a real pool for anything you intend to keep.

## Incremental streams

`-i` sends the difference between two snapshots. The source snapshot must still exist on the receiving side.

``` bash
zfs snapshot pool/data@2026-07-22
zfs send -i pool/data@2026-07-21 pool/data@2026-07-22 \
    | ssh backup zfs receive tank/data
```

`-I` sends every intermediate snapshot between the two, so the receiving side ends up with the same snapshot history rather than just the endpoints:

``` bash
zfs send -I pool/data@2026-07-21 pool/data@2026-07-28 | ...
```

The incremental source may also be a bookmark, which lets the sending side free the space held by the old snapshot while still being able to compute the difference:

``` bash
zfs bookmark pool/data@2026-07-21 pool/data#2026-07-21
zfs destroy pool/data@2026-07-21
zfs send -i pool/data#2026-07-21 pool/data@2026-07-22 | ...
```

See `Snapshots, Clones and Bookmarks </Basic Concepts/Datasets/Snapshots and Clones>` for what bookmarks are.

## Replicating a whole hierarchy

`-R` produces a replication stream package: the named dataset and all of its descendants, up to the named snapshot. On receive, properties, snapshots, descendant file systems and clones are preserved.

``` bash
zfs snapshot -r pool/home@2026-07-21
zfs send -R pool/home@2026-07-21 | ssh backup zfs receive -u tank/home
```

Combined with `-i`/`-I` it becomes the usual "make the destination look exactly like the source" tool. On the receiving side, `-F` then also destroys snapshots and file systems that no longer exist on the sending side, and rolls the target back to its most recent snapshot before receiving:

``` bash
zfs send -R -I pool/home@sunday pool/home@monday \
    | ssh backup zfs receive -F -u tank/home
```

`-F` discards data on the destination. Use `-n -v` first if you are not sure what a stream will do.

`-X` excludes named datasets from a recursive send, and `-s` lets a recursive send skip (with a warning) datasets whose snapshots are missing instead of aborting.

## Useful send options

`-c` (`--compressed`)  
Send blocks that are compressed on disk in their compressed form. The stream is smaller and both sides do less work, since nothing has to be decompressed and recompressed. This is the usual default choice for datasets with compression enabled.

`-L` (`--large-block`)  
Allow records larger than 128 KiB in the stream. Without it, a dataset with a larger `recordsize` is sent as smaller blocks, which is slower and changes the block layout on the receiving side. It has no effect if the `large_blocks` pool feature is disabled or `recordsize` was never set above 128 KiB.

`-e` (`--embed`)  
Send blocks that use embedded data (very small blocks stored inside the block pointer) in that form. Requires the `embedded_data` feature on both sides.

`-p` (`--props`)  
Include dataset properties in the stream. `-R` implies this.

`-w` (`--raw`)  
Send the data exactly as it is on disk. For encrypted datasets this means the stream stays encrypted, so a backup can be taken without loading the keys, and the receiving machine never needs them. See `Encryption </Basic Concepts/Data Storage/Encryption>`.

`-h` (`--holds`)  
Include user holds on the sent snapshots.

`-n -v` / `-P`  
Dry run with a size estimate; `-P` prints it in a machine-parsable form. Worth running before any large or destructive transfer.

## Useful receive options

`-u`  
Do not mount the received file system. On a backup server this is almost always what you want — the destination should not shadow local paths.

`-d` / `-e`  
Rewrite the target name: `-d` drops the first component of the source dataset name, `-e` keeps only the last one. Both are relative to the named target file system.

`-o property=value` / `-x property`  
Override a property carried in the stream, or exclude it so the local setting (or inheritance) wins. `-o readonly=on` on the destination prevents accidental writes that would force a rollback on the next incremental receive; `-x mountpoint` is a common way to keep a backup copy from claiming the source's mount point.

`-F`  
Roll the destination back to its most recent snapshot first, and for incremental replication streams destroy datasets and snapshots that are gone on the sending side.

`-s`  
Save the partially received state if the transfer is interrupted, so it can be resumed instead of restarted. See below.

## Resuming an interrupted transfer

A multi-terabyte initial replication over an unreliable link does not have to start over. When the receiving side used `-s`, the partially received state is kept and exposed as the `receive_resume_token` property of the target dataset:

``` bash
# receiving side
zfs receive -s tank/data
# ... connection dies ...
zfs get -H -o value receive_resume_token tank/data

# sending side, with that token
zfs send -t <token> | ssh backup zfs receive -s tank/data
```

This requires the `extensible_dataset` feature on the receiving pool. An abandoned partial receive can be cleaned up with `zfs receive -A`, which frees the space it holds.

## Practical notes

**Keep a common snapshot.** Retention on both sides must leave at least one snapshot (or bookmark on the sender) in common, otherwise the next incremental fails and a full resend is needed.

**Do not modify the destination.** Any write breaks the next incremental receive until the dataset is rolled back; `readonly=on` avoids it.

**ssh is often the bottleneck.** Both send and receive are bursty, so buffering the pipe on both sides (`mbuffer`, `dd` with a large block size) usually helps.

**Feature options must match.** Streams made with `-L`, `-c`, `-e` or `-w` need the corresponding features on the receiving pool.

Doing the snapshot, retention, hold and resume-token bookkeeping by hand gets tedious. Third-party tools built on `zfs send`/`receive` handle it — see `scheduling snapshots <snapshot-scheduling>`, since the same tools usually do both.

See the `FAQ </Project and Community/FAQ>` for stream caveats such as `hole_birth`.

## Further reading

- [zfs-send(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-send.8.html), [zfs-receive(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-receive.8.html)
- [zfs-bookmark(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-bookmark.8.html)
- [zfs-redact(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-redact.8.html) — sending a stream with selected data removed
- [zstream(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zstream.8.html) — inspecting and manipulating stream files
- `FAQ: Sending and Receiving Streams </Project and Community/FAQ>`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/Sharing.rst -->

# Sharing Datasets

ZFS can drive NFS and SMB exports from dataset properties, so a share follows the dataset instead of living in a separate config file that has to be kept in sync. Block-level export (iSCSI) works differently — it uses zvols and an external target framework.

## It is only a wrapper

**ZFS does not implement NFS or SMB.** The `sharenfs` and `sharesmb` properties generate configuration for the platform's normal server and then tell it to reload:

| Platform      | ZFS writes                    | ZFS then runs                  |
|---------------|-------------------------------|--------------------------------|
| Linux (NFS)   | `/etc/exports.d/ zfs.exports` | `/usr/sbin/exportfs`           |
| FreeBSD (NFS) | `/etc/zfs/exports`            | signals `mountd`               |
| Linux (SMB)   | a Samba *usershare*           | `net usershare add` / `delete` |

Everything else — authentication, Kerberos, ACL semantics, performance, tuning — is the server's job and is configured the server's way. The convenience is real, but so are the consequences:

**The server must already be installed and configured.** ZFS checks whether `exportfs` exists and quietly does nothing if it does not. Setting `sharenfs` on a host without nfs-utils appears to succeed while exporting nothing. Likewise `sharesmb` needs Samba listening on `127.0.0.1` with usershares enabled (`usershare max shares`, `usershare owner only`) before it will work at all.

**Two config files now describe your exports.** ZFS owns `/etc/exports.d/zfs.exports`; anything you wrote by hand is still in `/etc/exports`. Both are live. When a share does not behave, look at both, and at `exportfs -v` for what the kernel actually has.

**The option set is an allowlist, not passthrough.** Despite appearances, `sharenfs` does not accept arbitrary `exports(5)` options. On Linux the accepted keys are `sec`, `ro`, `rw` plus: `all_squash`, `anongid`, `anonuid`, `async`, `auth_nlm`, `crossmnt`, `fsid`, `fsuid`, `hide`, `insecure`, `insecure_locks`, `mountpoint`, `mp`, `no_acl`, `no_all_squash`, `no_auth_nlm`, `no_root_squash`, `no_subtree_check`, `no_wdelay`, `nohide`, `refer`, `replicas`, `root_squash`, `secure`, `secure_locks`, `subtree_check`, `sync`, `wdelay`. Anything else is rejected as a syntax error.

**When you outgrow it, turn it off.** For per-share Samba tuning, Kerberos beyond `sec=`, or export options outside that list, set the property to `off` and manage the export natively. Mixing both for the same dataset is what produces shares that reappear after a reboot or refuse to go away.

## NFS

``` bash
zfs set sharenfs=on pool/export
zfs set sharenfs=rw=@192.168.1.0/24,no_root_squash pool/export
zfs set sharenfs=off pool/export
```

`sharenfs=on` shares with the default options `sec=sys,rw,crossmnt,no_subtree_check`. Any other value is an option list, validated against the allowlist above and then translated into an `/etc/exports`-style entry.

Note the syntax: options are **comma-separated**, unlike [exports(5)](https://man7.org/linux/man-pages/man5/exports.5.html). This avoids quoting and makes the property easy to generate from scripts. On FreeBSD several option sets may be given, separated by semicolons, each applying to different hosts or networks.

With `sharenfs=off`, the dataset is not managed by ZFS at all — export it the traditional way through `/etc/exports` and `exportfs`.

Because each dataset is its own file system, a client mounting a parent will not automatically see child datasets unless `crossmnt` is in effect (it is, with `sharenfs=on`).

## SMB

``` bash
zfs set sharesmb=on pool/export
```

On Linux this uses **Samba usershares**: ZFS invokes `net(8)` to create a USERSHARE. Samba must be configured to permit usershares before this works.

Points to know:

- The share name is derived from the dataset name, with characters that are invalid in a resource name replaced by underscores.
- The share is created with the ACL `Everyone:F` and no guest access — Samba must be able to authenticate a real user. All finer-grained access control has to be done on the file system itself.
- Linux does not support the additional `sharesmb` options available on Solaris.

See also the Samba section of `Workload Tuning </Performance and Tuning/Workload Tuning>`.

## Applying shares

Datasets are shared and unshared automatically at boot and shutdown, and whenever the properties change:

``` bash
zfs share -a                 # share everything (part of the boot process)
zfs share pool/export
zfs unshare pool/export
zfs unshare -a
```

`zfs share -l` loads keys for encrypted file systems as they are mounted; with `keylocation=prompt` that blocks on the terminal.

## iSCSI and other block exports

There is no `shareiscsi` property in OpenZFS. Export a zvol instead, and point an iSCSI target framework (LIO/`targetcli`, SCST, or `ctld` on FreeBSD) at the resulting device:

``` bash
zfs create -V 100G pool/iscsi/lun0
ls -l /dev/zvol/pool/iscsi/lun0
```

The `volmode` property controls how a zvol appears to the OS:

`full` (alias `geom`)  
A fully-fledged block device, partitions included.

`dev`  
A block device with its partitions hidden — usually what you want for a LUN or a VM disk, since the host should not be scanning the guest's partition table.

`none`  
Not exposed outside ZFS at all. Still snapshottable, clonable and replicable — useful for backup targets.

`default`  
Follow the system-wide `zvol_volmode` tunable.

Set `volblocksize` at creation to match the consumer's I/O size; see `Workload Tuning </Performance and Tuning/Workload Tuning>`.

## Further reading

- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `sharenfs`, `sharesmb`, `volmode`, `volsize`
- [zfs-share(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zfs-share.8.html) — documents both `zfs share` and `zfs unshare`
- `Datasets and Properties </Basic Concepts/Datasets/Datasets and Properties>`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/TRIM.rst -->

# TRIM

TRIM (`BLKDISCARD`, ATA TRIM, SCSI UNMAP) tells a device which blocks the pool no longer uses, so an SSD can reclaim them for wear levelling and a thinly provisioned backing store can release the space. Without it, an SSD eventually believes every block it has ever been written to is still in use, and write performance degrades.

ZFS offers two modes: an automatic background one and an on-demand one. They are independent — a manual TRIM can be run regardless of the `autotrim` setting.

## Automatic TRIM

``` bash
zpool set autotrim=on pool
```

Default is `off`. When on, recently freed space is trimmed periodically. ZFS deliberately delays this so that small ranges aggregate into fewer, larger requests, which devices handle far better.

The caveat is real: continuous trimming can put significant stress on the underlying devices, and how well that is absorbed varies enormously between models. On lower-end hardware, periodic manual TRIM usually captures most of the benefit with much less disruption.

TRIM on L2ARC devices is separate — it is enabled by setting the `l2arc_trim_ahead` module parameter above 0.

## On-demand TRIM

``` bash
zpool trim pool
zpool trim -r 100M pool          # rate-limit, bytes/s per leaf vdev
zpool trim -w pool               # wait for completion
zpool trim -s pool               # suspend
zpool trim pool                  # ...and resume (no flags)
zpool trim -c pool               # cancel
zpool trim -a                    # all pools
```

Without `-r`, TRIM runs as fast as the devices allow, which on a busy pool is worth limiting. Progress is shown per device in `zpool status -t`.

`zpool trim -d` (`--secure`) requests a *secure* TRIM: the device guarantees the data on the trimmed blocks is erased. Not all SSDs support it. This is the option referenced when clearing free space after an encryption key compromise — see `Native Encryption </Basic Concepts/Data Storage/Encryption>`.

## Periodic TRIM with systemd

Per-pool weekly and monthly timer units ship with OpenZFS:

``` bash
systemctl enable zfs-trim-weekly@rpool.timer --now
systemctl enable zfs-trim-monthly@tank.timer --now
```

## Which devices can be trimmed

Block devices that support `BLKDISCARD` — SSDs, thin-provisioned LUNs — and file vdevs on file systems that support hole punching. Trimming a spinning disk does nothing.

If `zpool trim` reports that a device does not support TRIM, check the storage path: some HBAs and USB bridges do not pass the command through. See the ATA TRIM discussion in `Hardware </Performance and Tuning/Hardware>`.

## Further reading

- [zpool-trim(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-trim.8.html)
- [zpoolprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolprops.7.html) — `autotrim`
- [zpool-initialize(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-initialize.8.html) — the write-everything counterpart
- `Hardware </Performance and Tuning/Hardware>`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/Troubleshooting.rst -->

# Troubleshooting

Where to look when a pool misbehaves, how to read what ZFS tells you, and what to collect before filing a bug.

## First look

``` bash
zpool status -v                 # health, and the list of damaged files
zpool status -x                 # only pools with problems
zpool status -es                # unhealthy vdevs only, with slow-I/O counts
zpool events -v                 # the event history, most detail
dmesg -T | grep -i zfs          # kernel-level errors
zfs version
```

`zpool status -x` printing `all pools are healthy` rules out most of what follows.

## Reading `zpool status`

Pool health is one of three states: **ONLINE** (everything normal), **DEGRADED** (a device failed but redundancy is covering it), or **FAULTED** (corrupted metadata, or too few replicas left to function).

Individual vdevs report more detail:

`ONLINE`  
Working.

`DEGRADED`  
Checksum errors, slow I/Os, or I/O errors exceed acceptable levels. ZFS keeps using the device, flagging that something may be wrong.

`FAULTED`  
The device opened but its contents did not match expectations, or its error count is high enough that ZFS stopped using it.

`OFFLINE`  
Taken offline deliberately with `zpool offline`.

`REMOVED`  
Physically pulled while running. Detection is hardware-dependent.

`UNAVAIL`  
Could not be opened at all. If the pool was imported while the device was missing, it shows a GUID rather than a path — the path was never valid.

The three counter columns mean different things, and the distinction matters:

`READ` / `WRITE`  
I/O errors reported by the device itself.

`CKSUM`  
The device returned data that failed its checksum — silent corruption.

A damaged block that ZFS could reconstruct is charged to the disk that held the bad copy. A block it could **not** reconstruct — three damaged disks in a raidz2, say — cannot be attributed, so the checksum error is reported against *every* disk holding that block. A row of disks all showing CKSUM errors is therefore usually one unrecoverable block, not simultaneous failure of the whole row.

Non-zero CKSUM on a disk that reports no I/O errors more often indicates cabling, an HBA, or memory than the disk.

`zpool clear pool` resets the counters. It does not repair anything — fix the cause first, then clear, then watch whether the counters come back.

## Permanent errors

`zpool status -v` lists files with unrepairable errors. That data is gone: restore those files from a backup or a snapshot. If the listing shows a hex object number instead of a path, the file has already been deleted, or the dataset is not mounted.

Entries persist until a scrub confirms they are gone, so run a scrub after restoring. See `Scrub and Resilver </Basic Concepts/Operations/Scrub and Resilver>`.

Errors in metadata rather than a file, or the `<metadata>` marker, are more serious — that is the case redundancy exists for, and without it the pool may not be fully recoverable.

## A pool that will not import

Work up this ladder, least destructive first. **The options marked below destroy data** — read the next section before using any of them.

``` bash
zpool import                              # what is visible at all
zpool import -d /dev/disk/by-id           # scan a specific path
zpool import -o readonly=on -N pool       # look without changing anything
zpool import -f pool                      # last used by another system
zpool import -m pool                      # LOSES DATA: discards a missing log
zpool import -F -n pool                   # dry run: is rewind possible?
zpool import -F pool                      # LOSES DATA: discards transactions
zpool import -FX pool                     # LOSES MORE DATA: extended rewind
```

`zpool import` with no arguments and `-d` are safe — they only scan. `-f` overrides the "pool was last used by another system" guard; it does not itself discard anything, but importing a pool that is genuinely still active on another host will corrupt it.

`-o readonly=on -N` is the right first move on a pool you care about: it imports without mounting and without writing, so you can look before deciding.

### What each destructive option actually costs

`-m` — **discards the intent log.**  
This is data loss, and it is easy to miss because the flag reads like a convenience. A missing or dead SLOG holds synchronous writes that were acknowledged to applications but not yet written to the pool. Importing with `-m` throws them away: the pool comes up consistent, but recent transactions the application was told were durable are gone. For a database or an NFS server that is silent corruption at the application level, not at the ZFS level — ZFS will report the pool as healthy.

Before reaching for `-m`, try to make the log device readable again. This is also the argument for mirroring a SLOG.

`-F` — **discards the last few transaction groups.**  
Rewinds the pool to an earlier consistent state. Everything written after that point is irretrievably lost, and not every damaged pool can be recovered this way. Always run `-F -n` first: it reports whether the rewind would succeed without performing it.

`-X` — **extended rewind.**  
Searches further back in time, so it can lose correspondingly more. Use only after `-F` has failed.

If the pool has a checkpoint, `zpool import --rewind-to-checkpoint` is a cleaner and better-defined undo than `-F`, because you chose the point it returns to. Note that it too is irreversible once imported without `readonly`.

See `Changing Pool Layout </Basic Concepts/Pool Structure/Changing Pool Layout>` for checkpoints.

A pool that was **destroyed** is not immediately gone. `zpool import -D` lists destroyed pools, and importing with `-D` brings one back, as long as its devices have not been reused:

``` bash
zpool import -D                 # what can still be recovered
zpool import -D pool
```

Importing somewhere unusual — a rescue environment, or a pool whose mount points would collide with the running system — is what `-R` is for. It sets `altroot`, so every mount point is prefixed, and `cachefile=none` so the import is not remembered:

``` bash
zpool import -R /mnt -N pool
```

Device names that changed between boots are a common cause of a pool that "disappeared" — import with `-d /dev/disk/by-id` and see the `FAQ </Project and Community/FAQ>` on selecting `/dev/` names.

## A suspended pool

When connectivity to the underlying devices is lost, the pool is suspended and the `failmode` property decides what happens:

`wait`  
The default. Blocks all I/O until connectivity returns and the errors are cleared with `zpool clear`.

`continue`  
Returns `EIO` to new writes but still serves reads from healthy devices. Uncommitted writes stay blocked.

`panic`  
Prints a message and crashes the system, generating a dump.

A suspended pool with `failmode=wait` looks exactly like a hang: commands touching it block forever and are unkillable. Check `zpool status` for another pool, and `dmesg`, before concluding ZFS has deadlocked.

## Hung processes and slow I/O

*Symptom:* a `zfs` or `zpool` command never returns and cannot be killed.

*Usual cause:* a stuck kernel thread, a suspended pool, or genuinely slow hardware.

ZFS has a *deadman* timer for this. A pool sync taking longer than `zfs_deadman_synctime_ms`, or a single I/O longer than `zfs_deadman_ziotime_ms`, is declared hung. With the default `zfs_deadman_failmode=wait` this is only *logged* — so the evidence is in the logs, not on your terminal. The deadman is disabled automatically once a pool is suspended.

Slow but not hung storage is easier to see directly:

``` bash
zpool status -s                 # slow I/O count per leaf vdev
zpool iostat -l 1               # latency breakdown
zpool iostat -w                 # latency histograms
```

`-s` counts I/Os that took longer than `zio_slow_io_ms` (30 s by default). They did not necessarily fail — but a single disk accumulating them is the classic signature of a drive about to go, and on RAIDZ it drags the whole group down (see `RAIDZ </Basic Concepts/Pool Structure/RAIDZ>`).

## Log files

**Kernel log.** `dmesg -T`, `/var/log/syslog`, or wherever `rsyslogd` sends kernel messages. Stack traces from stuck threads land here — sometimes only once the deadman timer expires.

**ZFS debug messages.** The modules keep an internal log buffer, readable at `/proc/spl/kstat/zfs/dbgmsg`, when the module parameter [zfs_dbgmsg_enable](../../Performance and Tuning/Module Parameters.html#zfs-dbgmsg-enable) is 1. This is frequently what developers ask for.

**Per-pool I/O statistics.** `/proc/spl/kstat/zfs/<pool>/` on Linux.

**What was done to this pool.** `zpool history` replays the administrative commands the pool has seen — stored in the pool itself, so it survives reboots and moves with the pool to another host. Frequently the fastest way to answer "what changed?".

``` bash
zpool history pool
zpool history -l pool           # who, from which host
zpool history -i pool           # include internally logged events
```

Logging infrastructure — elasticsearch, fluentd, influxdb, splunk — makes correlating these with system events considerably easier.

## ZFS events

ZFS reports notable events through an event channel. The ZFS Event Daemon (`zed`) listens and acts on them; it is extensible, so scripts can subscribe and take action. The script usually installed at `/etc/zfs/zed.d/all-syslog.sh` writes a formatted message to syslog. See `zed(8)`.

``` bash
zpool events                    # history since module load, all pools
zpool events -v                 # full detail per event
zpool events -f                 # follow
```

The history lives in RAM and is capped by [zfs_zevent_len_max](../../Performance and Tuning/Module Parameters.html#zfs-zevent-len-max). `zed` throttles internally so a failing device cannot exhaust the system.

Each event carries a class used for filtering:

`sysevent.fs.zfs.*`  
Pool management — import, export, configuration updates, `zpool history` entries.

`ereport.*`  
Errors. One fault often produces several, as each layer reports it: a failing disk can raise an `ereport.io` on the read and an `ereport.fs.zfs.checksum` at the pool level. These correspond to the counters in `zpool status` — if you see errors there, matching ereports exist here.

`ereport.fs.zfs.delay`  
A slow I/O, including a RAIDZ child being put in sit-out.

The exact contents of verbose events change between versions; treat them as diagnostic detail, not a stable interface.

## Reporting a problem

Before opening an issue, confirm it is a bug rather than a support question — the `mailing lists </Project and Community/Mailing Lists>` are the place for the latter. Then collect:

- `zfs version` and the distribution and kernel version
- `zpool status -v` and `zpool get all <pool>`
- the relevant part of `dmesg` and of `/proc/spl/kstat/zfs/dbgmsg`
- `zpool events -v` around the failure
- non-default module parameters
- whether the system uses ECC memory, and whether it is virtualised
- a reproducer, if you have one — this matters more than anything else above

The `FAQ </Project and Community/FAQ>` has the full list and the issue tracker link.

## Further reading

- [zpool-status(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-status.8.html), [zpool-events(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-events.8.html), [zpool-import(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-import.8.html)
- [zpoolconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolconcepts.7.html) — `Device Failure and Recovery`
- [zed(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zed.8.html)
- `ZFS Messages </msg/index>` — the `ZFS-8000-*` codes from `zpool status`

---

<!-- source: openzfs-docs/Basic Concepts/Operations/index.rst -->

# Operations

Running a pool day to day: replicating it, keeping it healthy, exporting it to clients, and handing out administrative rights.

<div class="toctree" data-maxdepth="1">

Send and Receive Scrub and Resilver TRIM Sharing Delegated Administration Boot Process Troubleshooting

</div>

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/Caching.rst -->

# Caching and Auxiliary Devices

ZFS has one read cache in RAM (the ARC), an optional second read cache on disk (L2ARC), and two kinds of write-path device that are often mistaken for caches but are not: the separate intent log (SLOG) and the special allocation class.

Adding devices is easy and undoing it is not, so it is worth knowing which problem each one actually solves.

## ARC

The Adaptive Replacement Cache is ZFS' in-memory cache. It keeps both recently used and frequently used blocks, and adapts the balance between them, which is why it usually outperforms a simple LRU page cache.

Per dataset, `primarycache` controls what may enter it: `all` (the default), `metadata`, or `none`.

``` bash
zfs set primarycache=metadata pool/bigsequentialdata
zarcsummary                    # arc_summary before OpenZFS 2.4.0
zarcstat 1                     # arcstat before OpenZFS 2.4.0
cat /proc/spl/kstat/zfs/arcstats
```

RAM is by far the most effective ZFS "tuning knob". Before adding any cache device, check whether the ARC is simply too small — see `Module Parameters </Performance and Tuning/Module Parameters>` for `zfs_arc_max` and friends.

## L2ARC (`cache` vdev)

A cache device is a second-level read cache between RAM and the pool. It helps when the working set is much larger than RAM and the workload is **random reads of mostly static content**. It does nothing for writes.

``` bash
zpool add pool cache nvme0n1
zfs set secondarycache=metadata pool/data      # all | metadata | none
```

Properties of cache devices:

- They cannot be mirrored or part of a raidz group. A read error is simply reissued against the pool, so losing one is harmless.
- Their contents survive reboots (persistent L2ARC) and are restored asynchronously on import. This can be disabled with `l2arc_rebuild_enabled=0`. Devices smaller than 1 GiB do not get the metadata needed for a rebuild.
- **L2ARC costs RAM.** Every cached block needs a header in the ARC, so an oversized L2ARC shrinks the cache that actually matters. On a RAM-constrained system an L2ARC can make things slower.

## SLOG (`log` vdev)

The ZFS Intent Log satisfies POSIX durability requirements: `fsync()` and `O_SYNC` writes must be on stable storage before the call returns. The ZIL exists on every pool — by default it is allocated from blocks in the main pool. A `log` vdev just moves it to a dedicated device.

``` bash
zpool add pool log mirror nvme0n1 nvme1n1
```

Consequences worth being precise about:

- A SLOG is **not a write cache**. Asynchronous writes never touch the ZIL; they are aggregated in memory and written out at the next transaction group. If your workload has no synchronous writes, a SLOG changes nothing.
- It is only ever *read* after a crash, to replay what had not yet been committed.
- It should be a low-latency device with power-loss protection. Consumer SSDs without it will happily report data as stable that a power cut then loses.
- Multiple log devices load-balance and can be mirrored; raidz is not supported for the intent log.

Typical beneficiaries: NFS servers, databases, and VM hosts with sync-heavy guests. The `sync` and `logbias` dataset properties control the behavior — `logbias=throughput` bypasses the log devices for a dataset, and `sync=disabled` skips the ZIL entirely, trading recent-write durability for speed.

## Special vdev (`special` allocation class)

A special vdev is not a cache either — it is storage that permanently holds a specific class of blocks: metadata, the indirect blocks of user data, deduplication tables, and optionally small file blocks.

``` bash
zpool add pool special mirror nvme0n1 nvme1n1
```

Putting metadata on flash is usually the single biggest win available to a pool of spinning disks: directory traversal, `zfs list`, scrubs and resilvers all become dramatically faster. But because the blocks live *only* there, the vdev must be as redundant as the rest of the pool, and on a raidz pool it can never be removed again.

It has enough sharp edges to deserve its own page — see `Special vdev </Basic Concepts/Pool Structure/Special vdev>`.

## Choosing between them

| Symptom | What helps | Removable later? |
|----|----|----|
| Slow reads, ARC too small for working set | More RAM, then L2ARC | yes |
| Slow synchronous writes (NFS, databases, VMs) | SLOG with power-loss protection | yes |
| Slow metadata operations on spinning disks | special vdev (mirrored) | only if the pool has no raidz |
| Dedup table thrashing | dedup vdev (mirrored) | same as special |

## Further reading

- [zpoolconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolconcepts.7.html) — `Intent Log`, `Cache Devices`, `Special Allocation Class`
- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `primarycache`, `secondarycache`, `special_small_blocks`, `logbias`, `sync`
- `VDEVs </Basic Concepts/Pool Structure/VDEVs>`, `Workload Tuning </Performance and Tuning/Workload Tuning>`, `Module Parameters </Performance and Tuning/Module Parameters>`

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/Changing Pool Layout.rst -->

# Changing Pool Layout

Pools are not immutable, but the operations available differ sharply by vdev type — and some of them are one-way. This page collects what can be added, grown, replaced, and taken back out.

See `VDEVs </Basic Concepts/Pool Structure/VDEVs>` for the vocabulary and `RAIDZ </Basic Concepts/Pool Structure/RAIDZ>` for raidz geometry.

## Adding capacity

`zpool add` appends a new top-level vdev. The pool stripes across all top-level vdevs, so the new one starts taking writes immediately, but existing data is not rebalanced.

``` bash
zpool add pool mirror sdc sdd
zpool add -n pool mirror sdc sdd     # dry run — print the resulting layout
```

Match the new vdev's redundancy to the existing ones. `zpool add` will warn about a mismatch (adding a bare disk to a mirrored pool, say); overriding that warning with `-f` gives the pool a single point of failure that cannot be undone if raidz is involved.

## Growing existing vdevs

**Bigger disks.** Replace each device in a vdev with a larger one, one at a time, waiting for each resilver. Space becomes available only once *every* device in that mirror or raidz group has been replaced.

``` bash
zpool set autoexpand=on pool          # default is off
zpool replace pool sda sdX
# ...or, after growing a LUN underneath:
zpool online -e pool sda
```

`autoexpand=on` resizes the pool automatically when a device grows; otherwise `zpool online -e` does it explicitly.

**RAIDZ expansion.** A device can be attached to an existing raidz vdev to widen it:

``` bash
zpool attach pool raidz2-0 sdX
```

This reads all allocated data and rewrites it across the wider group; `zpool status` shows the progress. Redundancy is maintained throughout, and the expansion pauses if a disk fails until the vdev is healthy again. Points to be clear about:

- Fault tolerance does not change — a RAID-Z2 stays a RAID-Z2.
- Old blocks keep their original data-to-parity ratio, just spread over more disks; only new blocks use the wider ratio. Reported free space may therefore be slightly pessimistic until old data is rewritten.
- A raidz vdev can be expanded more than once.

## Mirrors

`zpool attach` on a mirror or a plain device adds another side: a single disk becomes a two-way mirror, a two-way becomes three-way. The new device resilvers immediately and any running scrub is cancelled. `zpool detach` removes a side.

``` bash
zpool attach pool sda sdb        # sda becomes a two-way mirror
zpool attach -s pool sda sdb     # sequential reconstruction, then auto-scrub
zpool detach pool sdb
```

`zpool split` peels one device off every mirror into a new pool — an instant, consistent copy of the whole pool. Every top-level vdev must be a mirror and no resilver may be in progress.

``` bash
zpool split pool newpool
```

## Replacing a failed device

``` bash
zpool replace pool sda sdX       # new device in a different slot
zpool replace pool sda           # same slot, device already swapped
zpool set autoreplace=on pool
```

`autoreplace=on` makes ZFS format and replace any new device appearing in the physical location of one that previously belonged to the pool; the default is `off`. See `Scrub and Resilver </Basic Concepts/Operations/Scrub and Resilver>` for what happens next.

## Hot spares

A `spare` vdev sits idle until an active device fails, then takes its place automatically.

``` bash
zpool create pool mirror sda sdb spare sdc
zpool add pool spare sdd
zpool remove pool sdd
```

Once a spare steps in, a new `spare` vdev appears in the configuration and stays there until the original device is replaced for real — at which point the spare goes back to being available. So a spare is a stopgap that buys time, not a replacement: the failed disk still has to be swapped.

``` bash
zpool replace pool sda sdNEW    # then the spare frees itself
zpool detach pool sdc           # cancel an in-progress spare replacement
```

Detaching the *original faulted device* instead makes the spare assume its place permanently, and removes it from the spare list of every pool using it.

Spares can be shared between pools, and that carries real risk: a pool currently using a shared spare cannot be exported, and if two pools are imported on different hosts and both lose a device at once, both may claim the same spare — which is not detected and can corrupt data. Share spares only within one host.

dRAID has its own integrated distributed spare capacity, which resilvers far faster; see `dRAID <dRAID Howto>`.

## Removing devices

`zpool remove` handles hot spares, cache and log devices trivially. Removing a **top-level data vdev** is the constrained case: it evacuates the vdev by copying its allocated data elsewhere, in the background, and permanently shrinks the pool.

``` bash
zpool remove pool mirror-1
zpool remove -n -p pool mirror-1     # estimate the mapping table cost first
zpool status pool                    # follow the evacuation
```

It works only if all of these hold:

- the pool contains **no** top-level raidz or draid vdev,
- all top-level vdevs have the same `ashift`,
- keys for all encrypted datasets are loaded,
- the `device_removal` feature is enabled.

Removal leaves behind an in-memory mapping table for the relocated blocks, which costs RAM for the life of the pool — `-n -p` reports how much. An I/O error during evacuation cancels the removal.

To take a device out of a mirror, use `zpool detach`, not `remove`.

> [!WARNING]
> **A raidz pool cannot shrink.** If the pool has any raidz or draid top-level vdev, no top-level vdev can ever be removed — including a `special` or `dedup` vdev added later, and including a plain disk added by mistake. The only fix is to recreate the pool and restore the data. Always `zpool add -n` first.

## Import and export

``` bash
zpool export pool
zpool import                     # list importable pools
zpool import pool
zpool import -d /dev/disk/by-id pool
zpool import -o readonly=on -N pool
```

Exporting flushes everything and marks the pool as cleanly detached, which is what makes moving it to another system safe. `-d` chooses which device paths to scan — using `/dev/disk/by-id` avoids the classic problem of `sdX` names shuffling between boots. See the FAQ on `selecting /dev/ names </Project and Community/FAQ>`.

## Checkpoints

A pool checkpoint is a whole-pool undo point, intended for risky administrative operations such as an upgrade:

``` bash
zpool checkpoint pool
# ...if it went badly:
zpool export pool
zpool import --rewind-to-checkpoint pool
# ...if it went well:
zpool checkpoint -d pool
```

While a checkpoint exists, `zpool remove`, `attach`, `detach`, `split` and `reguid` are all prohibited, and the space it pins may break reservation boundaries on a pool short of free space. `zpool status` shows that a checkpoint exists, and `zpool list` shows how much space it holds. Discard it as soon as the operation is confirmed good.

## Further reading

- [zpool-add(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-add.8.html), [zpool-attach(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-attach.8.html), [zpool-detach(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-detach.8.html)
- [zpool-replace(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-replace.8.html), [zpool-remove(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-remove.8.html), [zpool-split(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-split.8.html)
- [zpool-import(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-import.8.html), [zpool-export(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-export.8.html), [zpool-checkpoint(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-checkpoint.8.html)
- [zpoolprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolprops.7.html) — `autoexpand`, `autoreplace`

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/Feature Flags.rst -->

# Feature Flags

ZFS on-disk formats were originally versioned with a single number, which increased whenever the format changed. The numbered approach was suitable when development of ZFS was driven by a single organisation.

For distributed development of OpenZFS, version numbering was unsuitable. Any change to the number would have required agreement, across all implementations, of each change to the on-disk format.

OpenZFS feature flags – an alternative to traditional version numbering – allow **a uniquely named pool property for each change to the on-disk format**. This approach supports:

- format changes that are independent
- format changes that depend on each other.

## Feature states

Each feature is exposed as a pool property named `feature@<short-name>` and is in one of three states:

`disabled`  
The on-disk format change has not been made and will not be, unless an administrator enables it.

`enabled`  
Marked as enabled, but the on-disk format change has **not happened yet**. The pool can still be imported by software that does not know the feature — until something triggers the change, which may happen at any time and moves the feature to `active`.

`active`  
The format change is in effect. Software must support the feature to import the pool read-write.

``` bash
zpool get all pool | grep feature@
zpool get feature@large_blocks pool
```

**Features cannot be disabled once enabled.** Some can return from `active` to `enabled` when whatever used them is freed — for example `block_cloning` once the last cloned block is gone — but that is feature-specific.

Enabling a feature automatically enables anything it depends on.

## Read-only compatibility

Some format changes do not prevent other software from *reading* the pool. If every unsupported feature on a pool is read-only compatible, the pool can still be imported read-only:

``` bash
zpool import -o readonly=on pool
```

For each unsupported feature on an imported pool, the property `unsupported@<feature-name>` explains why the import was allowed: `inactive` (the feature is only `enabled`, so the format is still compatible) or `readonly` (it is read-only compatible and the pool was imported read-only).

## Compatibility

Where all *features* that are used by a pool are supported by multiple implementations of OpenZFS, the on-disk format is portable across those implementations.

Features that are exclusive when enabled should be periodically ported to all distributions.

## Compatibility feature sets

The `compatibility` pool property pins a pool to a named on-disk format, so it stays importable somewhere else — an older release, another OS, or a bootloader.

`off` (default)  
No restriction; any feature may be enabled.

`legacy`  
No features may be enabled at all — neither by `zpool upgrade` nor by setting `feature@…=enabled`, and the pool cannot be upgraded to a newer on-disk version. A deliberate safety catch.

`file[,file…]`  
One or more feature-set files. Only features present in **all** of the listed files may be enabled.

``` bash
zpool create -o compatibility=grub2-2.12 bpool ...
zpool set compatibility=openzfs-2.1-linux tank
zpool get compatibility tank
```

Names are resolved relative to `/etc/zfs/compatibility.d` (local, takes precedence) or `/usr/share/zfs/compatibility.d` (shipped by the distribution), or given as absolute paths. The shipped sets cover OpenZFS releases per platform (`openzfs-2.1-linux`, `openzfs-2.2`, `openzfs-2.3`, `openzfs-2.4`, `openzfs-2.0-freebsd`…), older ZoL and FreeBSD versions, GRUB (`grub2-2.06`, `grub2-2.12`), and yearly baselines (`compat-2018` … `compat-2021`).

``` bash
ls /usr/share/zfs/compatibility.d/
```

Two practical uses dominate: a **boot pool** restricted to what the bootloader understands, and a pool that must remain importable on an older system. Setting `compatibility` also stops `zpool status` from nagging about disabled features that are outside the chosen set.

## Upgrading a pool

``` bash
zpool upgrade                   # list pools with features not yet enabled
zpool upgrade -v                # what this build supports
zpool upgrade pool              # enable them on one pool
zpool upgrade -a                # ...on every pool
```

`zpool upgrade` enables all supported features, subject to `compatibility`: if a feature set is in force only features in that set are enabled, and with `legacy` nothing happens at all.

> [!WARNING]
> **Upgrading is one-way.** Features cannot be disabled afterwards. Once enabled features become `active`, the pool is no longer importable by software that does not support them — which includes an older kernel you might need to boot back into, a rescue USB stick, and the bootloader on a root pool.
>
> Upgrade deliberately, not reflexively because `zpool status` suggested it. A pool that is not upgraded keeps working; it just does not offer the newer features.

Note that `zpool status` reporting "some supported features are not enabled" is informational. On a root or boot pool in particular, check what your bootloader supports first — see the `Root on ZFS guides </Getting Started/index>`.

## `zfs upgrade` is a different thing

Datasets carry their own on-disk version, independent of the pool's features.

``` bash
zfs upgrade                     # file systems not at the latest version
zfs upgrade -v                  # versions this build supports
zfs upgrade -r pool/data        # upgrade a subtree
zfs upgrade -a                  # everything
```

The same one-way warning applies, with an extra consequence: after upgrading, `zfs send` streams generated from *new* snapshots of those file systems cannot be received by older ZFS versions either. If you replicate to an older system, that will break the replication, not just the local mount.

## Reference materials

[ZFS Feature Flags](http://web.archive.org/web/20160419064650/http://blog.delphix.com/csiden/files/2012/01/ZFS_Feature_Flags.pdf) (Christopher Siden, 2012-01, in the Internet Archive Wayback Machine) in particular: "… Legacy version numbers still exist for pool versions 1-28 …".

[zpool-features(7) man page](../../man/master/7/zpool-features.7.html) - OpenZFS

[zpool-features](http://illumos.org/man/5/zpool-features) (5) – illumos

## Feature flags implementation per OS

<div class="man_container">

</div>

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/RAIDZ.rst -->

# RAIDZ

## Introduction

RAIDZ is a variation on RAID-5 that allows for better distribution of parity and eliminates the RAID-5 “write hole” (in which data and parity become inconsistent after a power loss). Data and parity is striped across all disks within a raidz group.

A raidz group can have single, double, or triple parity, meaning that the raidz group can sustain one, two, or three failures, respectively, without losing any data. The `raidz1` vdev type specifies a single-parity raidz group; the `raidz2` vdev type specifies a double-parity raidz group; and the `raidz3` vdev type specifies a triple-parity raidz group. The `raidz` vdev type is an alias for raidz1.

A raidz group of N disks of size X with P parity disks can hold approximately (N-P)\*X bytes and can withstand P devices failing without losing data. The minimum number of devices in a raidz group is one more than the number of parity disks. The recommended number is between 3 and 9 to help increase performance.

## Space efficiency

Actual used space for a block in RAIDZ is based on several points:

- minimal write size is disk sector size (can be set via <span class="title-ref">ashift</span> vdev parameter)
- stripe width in RAIDZ is dynamic, and starts with at least one data block part, or up to `disks count` minus `parity number` parts of data block
- one block of data with size of `recordsize` is split equally via `sector size` parts and written on each stripe on RAIDZ vdev
- each stripe of data will have a part of block
- in addition to data one, two or three blocks of parity should be written, one per disk; so, for raidz2 of 5 disks there will be 3 blocks of data and 2 blocks of parity

Due to these inputs, if `recordsize` is less or equal to sector size, then RAIDZ's parity size will be effectively equal to mirror with same redundancy. For example, for raidz1 of 3 disks with `ashift=12` and `recordsize=4K` we will allocate on disk:

- one 4K block of data
- one 4K parity block

and usable space ratio will be 50%, same as with double mirror.

Another example for `ashift=12` and `recordsize=128K` for raidz1 of 3 disks:

- total stripe width is 3
- one stripe can have up to 2 data parts of 4K size because of 1 parity blocks
- we will have 128K/8k = 16 stripes with 8K of data and 4K of parity each
- 16 stripes each with 12k, means we write 192k to store 128k

so usable space ratio in this case will be 66%.

The more disks RAIDZ has, the wider the stripe, the greater the space efficiency.

You can find actual parity cost per RAIDZ size here:

<iframe src="https://docs.google.com/spreadsheets/d/e/2PACX-1vRDgvK_cjwpLZBQcneGIS2cmEExUgqUQPblUmGGVXgG1zt-2YR3INFiWMMuYnbo5bK94t1aYGbtoLCS/pubhtml?widget=true&amp;headers=false" height="1000px" width="100%"></iframe>

([source](https://docs.google.com/spreadsheets/d/1_CO8x03VICdiIMulDjQi9NDBd53qFpUreMQVrF1uS28/edit?usp=sharing))

## Performance considerations

### Write

A stripe spans across all drives in the array. A one block write will write the stripe part onto each disk. A RAIDZ vdev has a write IOPS of the slowest disk in the array in the worst case because the write operation of all stripe parts must be completed on each disk.

### Read

A read touches only the columns the block actually occupies, not the whole group. A block of `N` sectors that does not fill a complete stripe row is laid out across `N` data columns; the rest of the group is untouched. Parity is not read at all on a healthy read — it is fetched only when data is missing, or during a scrub or resilver.

So the width of the vdev is not what decides read behavior — the ratio between block size and stripe width is:

- When a block spans **all** data columns — the usual case, since the default `recordsize` of 128 KiB fills any realistic group — every read costs one I/O on every data disk. Random-read IOPS then works out roughly the same as a single disk's, however wide the group.
- When blocks are **small** relative to the group — a database with `recordsize=8K` or `16K` on a wide vdev — each read lands on only a few disks, and concurrent reads to different blocks proceed in parallel. IOPS does scale in that regime, at the cost of the poor space efficiency small records have on RAIDZ (see above).

Streaming bandwidth scales with the number of data disks in both cases.

The rule of thumb "RAIDZ gives you the IOPS of one disk" is therefore about the default large-record configuration, not a property of RAIDZ itself. It is still the right assumption for general-purpose pools, and mirrors remain the better choice when random-read IOPS is the binding constraint.

#### One slow disk

Because a read completes only when every column it spans has returned, its latency is that of the slowest disk involved. A single sick drive can therefore drag down a whole group ([\#9375](https://github.com/openzfs/zfs/issues/9375)).

Since OpenZFS 2.4 this is detected and worked around: a persistently slow child is put in a *sit out* state, during which reads skip it and reconstruct its data from parity. Writes still go to it, so redundancy is maintained, and scrubs always read it. Up to `nparity` disks may sit out at once. The period is set by `vdev_read_sit_out_secs` (default 600 s; `0` disables detection entirely). Each sit-out bumps the vdev's `slow_ios` counter and posts an `ereport.fs.zfs.delay` event.

## Expansion

A raidz vdev can be widened by attaching another device to it:

``` bash
zpool attach pool raidz2-0 sdX
```

Fault tolerance is unchanged — a RAID-Z2 stays a RAID-Z2 — and blocks written before the expansion keep their original data-to-parity ratio, just spread over more disks. Only newly written blocks use the wider ratio. See `Changing Pool Layout </Basic Concepts/Pool Structure/Changing Pool Layout>`.

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/Special vdev.rst -->

# Special vdev

A `special` vdev is a top-level vdev that holds a specific *allocation class* rather than general pool data: metadata, the indirect blocks of user data, deduplication tables, and — optionally, per dataset — small file blocks.

It is not a cache. The blocks routed there exist **only** there. That single fact drives everything else on this page.

> [!WARNING]
> A `special` vdev must be at least as redundant as the pool's normal vdevs. Losing it loses the pool, exactly as losing any other top-level vdev would. Never add one as a single device to a redundant pool.

## Why it helps

On a pool of spinning disks, metadata access is the dominant source of random I/O: directory traversal, `zfs list`, `find`, backup scans, and — most visibly — scrub and resilver, which must walk the whole block tree. Moving that class onto flash converts those random reads into something the pool can actually serve, without paying for an all-flash pool.

This is usually a larger and more reliable win than adding an L2ARC, because it is a permanent placement rather than a cache that must warm up and that costs ARC headers. See `Caching and Auxiliary Devices </Basic Concepts/Pool Structure/Caching>`.

## Adding one

``` bash
zpool add pool special mirror nvme0n1 nvme1n1
zpool list -v pool                  # per-vdev usage, special class included
```

A pool must already have at least one normal vdev before `special` or `dedup` devices can be assigned. Multiple special vdevs load-balance allocations between them.

## What actually lands there

The selection happens per block, in this order:

1.  **Deduplication tables** go to a `dedup` vdev if the pool has one; otherwise to the special vdev. Setting the `zfs_ddt_data_is_special` module parameter to 0 keeps them out of the special class.
2.  **Metadata** — every object type ZFS marks as metadata — goes to the special class.
3.  **Indirect blocks of user data** (any block above level 0) go there too, controlled by `zfs_user_indirect_is_special` (default on). These are the block pointers, so this is much of what makes tree walks fast.
4.  **Small user data blocks** go there only if the dataset opts in via `special_small_blocks` — and only while the class is below its metadata reserve, see below.
5.  Everything else goes to the normal class.

The **ZIL** is a separate case. An intent log block is allocated from, in order: a dedicated `log` vdev, then log space reserved on the special vdev, then the special class proper, then log space reserved on normal vdevs, then the normal class. So a special vdev absorbs the ZIL when there is no SLOG, but a SLOG always wins.

## Small blocks: `special_small_blocks`

``` bash
zfs set special_small_blocks=32K pool/data
```

Blocks whose size is less than or equal to this value — measured **after compression and encryption** — are placed in the special class. The default is 0, meaning the feature is off; the maximum is the maximum block size (16 MiB). It is a per-dataset property, so you can enable it only where it pays.

Two things surprise people here:

**It is compared against the physical size.** A 128 KiB record that compresses to 20 KiB counts as a 20 KiB block. Setting the threshold near your `recordsize` will therefore pull far more onto the special vdev than expected — for a well-compressing dataset, potentially all of it.

**There is a metadata reserve.** Small blocks are only accepted while the special class is below `100 - zfs_special_class_metadata_reserve_pct` percent full — 75% by default. The last quarter is kept for metadata alone. This is a floor for metadata, not a ceiling for the vdev: metadata itself may fill it completely.

## When it fills up

Allocations that no longer fit spill back into the normal class. Nothing fails, and no data is lost — but the metadata written from that point on lands on the slow disks, and the benefit quietly degrades. Existing blocks are never migrated, in either direction.

This makes monitoring the fill level worthwhile:

``` bash
zpool list -v pool
```

Sizing is workload-dependent and hard to predict from first principles. The honest approach is to measure the pool you actually have — `zdb -bbb pool` reports space usage broken down by block type, from which the metadata total can be read off — and then leave generous headroom, because the cost of guessing low is a vdev you cannot shrink.

## Removing one

``` bash
zpool remove pool special-1
```

This works only under the same constraints as any top-level vdev removal: the pool must contain **no** raidz or draid top-level vdev, all top-level vdevs must share the same `ashift`, keys for encrypted datasets must be loaded, and the `device_removal` feature must be enabled.

The practical consequence is blunt: **on a raidz pool, a special vdev can never be removed.** Adding one is a permanent decision. See `Changing Pool Layout </Basic Concepts/Pool Structure/Changing Pool Layout>`.

## Related vdev types

`dedup`  
The same idea restricted to deduplication tables. Use it when dedup is enabled and you want its table isolated from metadata. Same redundancy requirement, same removal constraints. See `Deduplication </Basic Concepts/Data Storage/Deduplication>`.

`log` (SLOG)  
Not an allocation class in the same sense — it holds the intent log and is read only after a crash. Losing a modern SLOG costs at most the last few seconds of synchronous writes, not the pool.

`cache` (L2ARC)  
A genuine cache: a second copy of data that also lives in the pool. Losing it is harmless.

## Further reading

- [zpoolconcepts(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zpoolconcepts.7.html) — `Special Allocation Class`
- [zfsprops(7)](https://openzfs.github.io/openzfs-docs/man/master/7/zfsprops.7.html) — `special_small_blocks`
- [zpool-add(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-add.8.html), [zpool-remove(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-remove.8.html)
- `VDEVs </Basic Concepts/Pool Structure/VDEVs>`, `Caching and Auxiliary Devices </Basic Concepts/Pool Structure/Caching>`

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/VDEVs.rst -->

# VDEVs

## What is a VDEV?

A vdev (virtual device) is a fundamental building block of ZFS storage pools. It represents a logical grouping of physical storage devices, such as hard drives, SSDs, or partitions.

## What is a leaf vdev?

A leaf vdev is the most basic type of vdev, which directly corresponds to a physical storage device. It is the endpoint of the storage hierarchy in ZFS.

## What is a top-level vdev?

Top-level vdevs are the direct children of the root vdev. They can be single devices or logical groups that aggregate multiple leaf vdevs (like mirrors or RAIDZ groups). ZFS dynamically stripes data across all top-level vdevs in a pool.

## What is a root vdev?

The root vdev is the top of the pool hierarchy. It aggregates all top-level vdevs into a single logical storage unit (the pool).

## What are the different types of vdevs?

OpenZFS supports several types of vdevs. Top-level vdevs carry data and provide redundancy:

- **Single device**: A lone disk, file or partition used as a top-level vdev. It provides no redundancy, and its loss loses the whole pool. Note that there is no "stripe" vdev type in ZFS — striping is what the pool does *across* its top-level vdevs, not a vdev in its own right.

- **Mirror**: A vdev that stores the same data on two or more drives for redundancy.

- `RAIDZ </Basic Concepts/Pool Structure/RAIDZ>`: A vdev that uses parity to provide fault tolerance, similar to traditional RAID 5/6. There are three levels of RAIDZ:

  > - **RAIDZ1**: Single parity, similar to RAID 5. Requires at least 2 disks (3+ recommended), can tolerate one drive failure.
  > - **RAIDZ2**: Double parity, similar to RAID 6. Requires at least 3 disks (5+ recommended), can tolerate two drive failures.
  > - **RAIDZ3**: Triple parity. Requires at least 4 disks (7+ recommended), can tolerate three drive failures.

- `dRAID </Basic Concepts/Pool Structure/dRAID Howto>`: Distributed RAID. A vdev that provides distributed parity and hot spares across multiple drives, allowing for much faster rebuild performance after a failure.

Auxiliary vdevs provide specific functionality:

- **Spare**: A drive that acts as a hot spare, automatically replacing a failed drive in another vdev.
- **Cache (L2ARC)**: A Level 2 ARC vdev used for caching frequently accessed data to improve random read performance. It holds only a second copy of data that is already in the pool, so losing it is harmless.
- **Log (SLOG)**: A separate log vdev (SLOG) used to store the ZFS Intent Log (ZIL) for improved synchronous write performance. It is not a write cache — only synchronous writes use it.
- **Special**: A vdev dedicated to storing metadata, and optionally small file blocks and the Dedup Table (DDT).
- **Dedup**: A vdev dedicated strictly to storing the Deduplication Table (DDT).

`special` and `dedup` vdevs are the only data the pool has for those blocks, so they must be as redundant as the pool's normal vdevs — losing one loses the pool. See `Caching and Auxiliary Devices </Basic Concepts/Pool Structure/Caching>` for when each of these is worth adding.

## How do vdevs relate to storage pools?

Vdevs are the building blocks of ZFS storage pools. A storage pool (zpool) is created by combining one or more top-level vdevs. The overall performance, capacity, and redundancy of the storage pool depend on the configuration and types of vdevs used.

Here is an example layout as seen in [zpool-status(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-status.8.html) output for a pool with two RAIDZ1 top-level vdevs and 10 leaf vdevs:

    datapoolname (root vdev)
      raidz1-0 (top-level vdev)
        /dev/dsk/disk0 (leaf vdev)
        /dev/dsk/disk1 (leaf vdev)
        /dev/dsk/disk2 (leaf vdev)
        /dev/dsk/disk3 (leaf vdev)
        /dev/dsk/disk4 (leaf vdev)
      raidz1-1 (top-level vdev)
        /dev/dsk/disk5 (leaf vdev)
        /dev/dsk/disk6 (leaf vdev)
        /dev/dsk/disk7 (leaf vdev)
        /dev/dsk/disk8 (leaf vdev)
        /dev/dsk/disk9 (leaf vdev)

## How does ZFS handle vdev failures?

Redundancy in ZFS lives **inside** a top-level vdev, not across them. A mirror survives the loss of all but one of its leaf vdevs, and a raidz*N* survives the loss of *N*. When a leaf vdev fails, ZFS marks it "faulted", keeps serving reads and writes from the surviving members of that same top-level vdev, and reconstructs the missing data from them.

The corollary matters more than the rule: **if a top-level vdev is lost, the pool is lost.** Because data is striped across all top-level vdevs, there is no copy of its contents anywhere else. A single non-redundant disk added to an otherwise mirrored pool therefore puts the entire pool at the mercy of that one disk.

Administrators can [zpool-replace(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-replace.8.html) a failed leaf vdev with a new one and ZFS will automatically resilver (rebuild) the data onto it to return the pool to a healthy state. See `Scrub and Resilver </Basic Concepts/Operations/Scrub and Resilver>`.

## How do I manage vdevs in ZFS?

Vdevs are managed using the [zpool(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool.8.html) command-line utility. Common operations include:

- **Creating a pool**: <span class="title-ref">zpool create</span> allows you to specify the vdev layout. See [zpool-create(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-create.8.html).
- **Adding vdevs**: <span class="title-ref">zpool add</span> attaches new top-level vdevs to an existing pool, expanding its capacity and performance (by increasing stripe width). See [zpool-add(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-add.8.html).
- **Widening a vdev**: <span class="title-ref">zpool attach</span> adds a device to a mirror, or to an existing raidz group (RAIDZ expansion). See [zpool-attach(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-attach.8.html).
- **Removing vdevs**: <span class="title-ref">zpool remove</span> can remove certain types of top-level vdevs evacuating their data to other vdevs. It is not possible at all if the pool contains a raidz or draid top-level vdev. See [zpool-remove(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-remove.8.html).
- **Replacing drives**: <span class="title-ref">zpool replace</span> swaps a failed or small drive with a new one. See [zpool-replace(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-replace.8.html).
- **Monitoring status**: <span class="title-ref">zpool status</span> shows the health and layout of all vdevs. See [zpool-status(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-status.8.html).
- **Monitoring performance**: <span class="title-ref">zpool iostat</span> displays I/O statistics for the pool and individual vdevs. See [zpool-iostat(8)](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-iostat.8.html).

`Changing Pool Layout </Basic Concepts/Pool Structure/Changing Pool Layout>` covers these operations and their constraints in detail.

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/dRAID Howto.rst -->

# dRAID

> [!NOTE]
> This page describes functionality which has been added for the OpenZFS 2.1.0 release, it is not in the OpenZFS 2.0.0 release.

## Introduction

[dRAID](https://docs.google.com/presentation/d/1uo0nBfY84HIhEqGWEx-Tbm8fPbJKtIP3ICo4toOPcJo/edit) is a variant of raidz that provides integrated distributed hot spares which allows for faster resilvering while retaining the benefits of raidz. A dRAID vdev is constructed from multiple internal raidz groups, each with D data devices and P parity devices. These groups are distributed over all of the children in order to fully utilize the available disk performance. This is known as parity declustering and it has been an active area of research. The image below is simplified, but it helps illustrate this key difference between dRAID and raidz.

![draid1](/_static/img/raidz_draid.png)

Additionally, a dRAID vdev must shuffle its child vdevs in such a way that regardless of which drive has failed, the rebuild IO (both read and write) will distribute evenly among all surviving drives. This is accomplished by using carefully chosen precomputed permutation maps. This has the advantage of both keeping pool creation fast and making it impossible for the mapping to be damaged or lost.

Another way dRAID differs from raidz is that it uses a fixed stripe width (padding as necessary with zeros). This allows a dRAID vdev to be sequentially resilvered, however the fixed stripe width significantly effects both usable capacity and IOPS. For example, with the default D=8 and 4k disk sectors the minimum allocation size is 32k. If using compression, this relatively large allocation size can reduce the effective compression ratio. When using ZFS volumes and dRAID the default volblocksize property is increased to account for the allocation size. If a dRAID pool will hold a significant amount of small blocks, it is recommended to also add a mirrored special vdev to store those blocks.

In regards to IO/s, performance is similar to raidz since for any read all D data disks must be accessed. Delivered random IOPS can be reasonably approximated as floor((N-S)/(D+P))\*\<single-drive-IOPS\>.

In summary dRAID can provide the same level of redundancy and performance as raidz, while also providing a fast integrated distributed spare.

## Create a dRAID vdev

A dRAID vdev is created like any other by using the `zpool create` command and enumerating the disks which should be used.

    # zpool create <pool> draid[1,2,3] <vdevs...>

Like raidz, the parity level is specified immediately after the `draid` vdev type. However, unlike raidz additional colon separated options can be specified. The most important of which is the `:<spares>s` option which controls the number of distributed hot spares to create. By default, no spares are created. The `:<data>d` option can be specified to set the number of data devices to use in each RAID stripe (D+P). When unspecified reasonable defaults are chosen.

    # zpool create <pool> draid[<parity>][:<data>d][:<children>c][:<spares>s] <vdevs...>

- **parity** - The parity level (1-3). Defaults to one.
- **data** - The number of data devices per redundancy group. In general a smaller value of D will increase IOPS, improve the compression ratio, and speed up resilvering at the expense of total usable capacity. Defaults to 8, unless N-P-S is less than 8.
- **children** - The expected number of children. Useful as a cross-check when listing a large number of devices. An error is returned when the provided number of children differs.
- **spares** - The number of distributed hot spares. Defaults to zero.

For example, to create an 11 disk dRAID pool with 4+1 redundancy and a single distributed spare the command would be:

    # zpool create tank draid:4d:1s:11c /dev/sd[a-k]
    # zpool status tank

      pool: tank
     state: ONLINE
    config:

            NAME                  STATE     READ WRITE CKSUM
            tank                  ONLINE       0     0     0
              draid1:4d:11c:1s-0  ONLINE       0     0     0
                sda               ONLINE       0     0     0
                sdb               ONLINE       0     0     0
                sdc               ONLINE       0     0     0
                sdd               ONLINE       0     0     0
                sde               ONLINE       0     0     0
                sdf               ONLINE       0     0     0
                sdg               ONLINE       0     0     0
                sdh               ONLINE       0     0     0
                sdi               ONLINE       0     0     0
                sdj               ONLINE       0     0     0
                sdk               ONLINE       0     0     0
            spares
              draid1-0-0          AVAIL

Note that the dRAID vdev name, `draid1:4d:11c:1s`, fully describes the configuration and all of disks which are part of the dRAID are listed. Furthermore, the logical distributed hot spare is shown as an available spare disk.

## Rebuilding to a Distributed Spare

One of the major advantages of dRAID is that it supports both sequential and traditional healing resilvers. When performing a sequential resilver to a distributed hot spare the performance scales with the number of disks divided by the stripe width (D+P). This can greatly reduce resilver times and restore full redundancy in a fraction of the usual time. For example, the following graph shows the observed sequential resilver time in hours for a 90 HDD based dRAID filled to 90% capacity.

![draid-resilver](/_static/img/draid-resilver-hours.png)

When using dRAID and a distributed spare, the process for handling a failed disk is almost identical to raidz with a traditional hot spare. When a disk failure is detected the ZFS Event Daemon (ZED) will start rebuilding to a spare if one is available. The only difference is that for dRAID a sequential resilver is started, while a healing resilver must be used for raidz.

    # echo offline >/sys/block/sdg/device/state
    # zpool replace -s tank sdg draid1-0-0
    # zpool status

      pool: tank
     state: DEGRADED
    status: One or more devices is currently being resilvered.  The pool will
            continue to function, possibly in a degraded state.
    action: Wait for the resilver to complete.
      scan: resilver (draid1:4d:11c:1s-0) in progress since Tue Nov 24 14:34:25 2020
            3.51T scanned at 13.4G/s, 1.59T issued 6.07G/s, 6.13T total
            326G resilvered, 57.17% done, 00:03:21 to go
    config:

            NAME                  STATE     READ WRITE CKSUM
            tank                  DEGRADED     0     0     0
              draid1:4d:11c:1s-0  DEGRADED     0     0     0
                sda               ONLINE       0     0     0  (resilvering)
                sdb               ONLINE       0     0     0  (resilvering)
                sdc               ONLINE       0     0     0  (resilvering)
                sdd               ONLINE       0     0     0  (resilvering)
                sde               ONLINE       0     0     0  (resilvering)
                sdf               ONLINE       0     0     0  (resilvering)
                spare-6           DEGRADED     0     0     0
                  sdg             UNAVAIL      0     0     0
                  draid1-0-0      ONLINE       0     0     0  (resilvering)
                sdh               ONLINE       0     0     0  (resilvering)
                sdi               ONLINE       0     0     0  (resilvering)
                sdj               ONLINE       0     0     0  (resilvering)
                sdk               ONLINE       0     0     0  (resilvering)
            spares
              draid1-0-0          INUSE     currently in use

While both types of resilvering achieve the same goal it's worth taking a moment to summarize the key differences.

- A traditional healing resilver scans the entire block tree. This means the checksum for each block is available while it's being repaired and can be immediately verified. The downside is this creates a random read workload which is not ideal for performance.
- A sequential resilver instead scans the space maps in order to determine what space is allocated and what must be repaired. This rebuild process is not limited to block boundaries and can sequentially reads from the disks and make repairs using larger I/Os. The price to pay for this performance improvement is that the block checksums cannot be verified while resilvering. Therefore, a scrub is started to verify the checksums after the sequential resilver completes.

For a more in depth explanation of the differences between sequential and healing resilvering check out these [sequential resilver](https://docs.google.com/presentation/d/1vLsgQ1MaHlifw40C9R2sPsSiHiQpxglxMbK2SMthu0Q/edit#slide=id.g995720a6cf_1_39) slides which were presented at the OpenZFS Developer Summit.

## Rebalancing

Distributed spare space can be made available again by simply replacing any failed drive with a new drive. This process is called rebalancing and is essentially a resilver. When performing rebalancing a healing resilver is recommended since the pool is no longer degraded. This ensures all checksums are verified when rebuilding to the new disk and eliminates the need to perform a subsequent scrub of the pool.

    # zpool replace tank sdg sdl
    # zpool status

      pool: tank
     state: DEGRADED
    status: One or more devices is currently being resilvered.  The pool will
            continue to function, possibly in a degraded state.
    action: Wait for the resilver to complete.
      scan: resilver in progress since Tue Nov 24 14:45:16 2020
            6.13T scanned at 7.82G/s, 6.10T issued at 7.78G/s, 6.13T total
            565G resilvered, 99.44% done, 00:00:04 to go
    config:

            NAME                  STATE     READ WRITE CKSUM
            tank                  DEGRADED     0     0     0
              draid1:4d:11c:1s-0  DEGRADED     0     0     0
                sda               ONLINE       0     0     0  (resilvering)
                sdb               ONLINE       0     0     0  (resilvering)
                sdc               ONLINE       0     0     0  (resilvering)
                sdd               ONLINE       0     0     0  (resilvering)
                sde               ONLINE       0     0     0  (resilvering)
                sdf               ONLINE       0     0     0  (resilvering)
                spare-6           DEGRADED     0     0     0
                  replacing-0     DEGRADED     0     0     0
                    sdg           UNAVAIL      0     0     0
                    sdl           ONLINE       0     0     0  (resilvering)
                  draid1-0-0      ONLINE       0     0     0  (resilvering)
                sdh               ONLINE       0     0     0  (resilvering)
                sdi               ONLINE       0     0     0  (resilvering)
                sdj               ONLINE       0     0     0  (resilvering)
                sdk               ONLINE       0     0     0  (resilvering)
            spares
           draid1-0-0          INUSE     currently in use

After the resilvering completes the distributed hot spare is once again available for use and the pool has been restored to its normal healthy state.

---

<!-- source: openzfs-docs/Basic Concepts/Pool Structure/index.rst -->

# Pool Structure

How a pool is assembled out of devices, what redundancy each layout gives you, and what can still be changed afterwards.

<div class="toctree" data-maxdepth="1">

VDEVs RAIDZ dRAID Howto Caching Special vdev Changing Pool Layout Feature Flags

</div>

---

<!-- source: openzfs-docs/Basic Concepts/index.rst -->

# Basic Concepts

How OpenZFS is put together and what its features actually do.

If you are new to ZFS, read `Copy-on-Write </Basic Concepts/Copy-on-write>` first — most of what follows is a consequence of it — and then `VDEVs </Basic Concepts/Pool Structure/VDEVs>`, since pool layout is the decision that is hardest to change later.

These pages explain concepts and trade-offs; the [man pages](../man/index.html) remain the reference for exact syntax and options.

<div class="toctree" data-maxdepth="2">

Copy-on-write Pool Structure/index Datasets/index Data Storage/index Operations/index

</div>

---

<!-- source: openzfs-docs/Performance and Tuning/Hardware.rst -->

# Hardware

<div class="contents" data-local="">

Table of Contents

</div>

## Introduction

Storage before ZFS involved rather expensive hardware that was unable to protect against silent corruption and did not scale very well. The introduction of ZFS has enabled people to use far less expensive hardware than previously used in the industry with superior scaling. This page attempts to provide some basic guidance to people buying hardware for use in ZFS-based servers and workstations.

Hardware that adheres to this guidance will enable ZFS to reach its full potential for performance and reliability. Hardware that does not adhere to it will serve as a handicap. Unless otherwise stated, such handicaps apply to all storage stacks and are by no means specific to ZFS. Systems built using competing storage stacks will also benefit from these suggestions.

## BIOS / CPU microcode updates

Running the latest BIOS and CPU microcode is highly recommended.

### Background

Computer microprocessors are very complex designs that often have bugs, which are called errata. Modern microprocessors are designed to utilize microcode. This puts part of the hardware design into quasi-software that can be patched without replacing the entire chip. Errata are often resolved through CPU microcode updates. These are often bundled in BIOS updates. In some cases, the BIOS interactions with the CPU through machine registers can be modified to fix things with the same microcode. If a newer microcode is not bundled as part of a BIOS update, it can often be loaded by the operating system bootloader or the operating system itself.

## ECC Memory

Bit flips can have fairly dramatic consequences for all computer filesystems and ZFS is no exception. No technique used in ZFS (or any other filesystem) is capable of protecting against bit flips. Consequently, ECC Memory is highly recommended.

### Background

Ordinary background radiation will randomly flip bits in computer memory, which causes undefined behavior. These are known as "bit flips". Each bit flip can have any of four possible consequences depending on which bit is flipped:

- Bit flips can have no effect.
  - Bit flips that have no effect occur in unused memory.
- Bit flips can cause runtime failures.
  - This is the case when a bit flip occurs in something read from disk.
  - Failures are typically observed when program code is altered.
  - If the bit flip is in a routine within the system's kernel or /sbin/init, the system will likely crash. Otherwise, reloading the affected data can clear it. This is typically achieved by a reboot.
- It can cause data corruption.
  - This is the case when the bit is in use by data being written to disk.
  - If the bit flip occurs before ZFS' checksum calculation, ZFS will not realize that the data is corrupt.
  - If the bit flip occurs after ZFS' checksum calculation, but before write-out, ZFS will detect it, but it might not be able to correct it.
- It can cause metadata corruption.
  - This is the case when a bit flips in an on-disk structure being written to disk.
  - If the bit flip occurs before ZFS' checksum calculation, ZFS will not realize that the metadata is corrupt.
  - If the bit flip occurs after ZFS' checksum calculation, but before write-out, ZFS will detect it, but it might not be able to correct it.
  - Recovery from such an event will depend on what was corrupted. In the worst case, a pool could be rendered unimportable.
    - All filesystems have poor reliability in their absolute worst case bit-flip failure scenarios. Such scenarios should be considered extraordinarily rare.

## Drive Interfaces

### SAS versus SATA

ZFS depends on the block device layer for storage. Consequently, ZFS is affected by the same things that affect other filesystems, such as driver support and non-working hardware. Consequently, there are a few things to note:

- Never place SATA disks into a SAS expander without a SAS interposer.
  - If you do this and it does work, it is the exception, rather than the rule.
- Do not expect SAS controllers to be compatible with SATA port multipliers.
  - This configuration is typically not tested.
  - The disks could be unrecognized.
- Support for SATA port multipliers is inconsistent across OpenZFS platforms
  - Linux drivers generally support them.
  - Illumos drivers generally do not support them.
  - FreeBSD drivers are somewhere between Linux and Illumos in terms of support.

### USB Hard Drives and/or Adapters

These have problems involving sector size reporting, SMART passthrough, the ability to set ERC, and other areas. ZFS will perform as well on such devices as they are capable of allowing, but try to avoid them. They should not be expected to have the same up-time as SAS and SATA drives and should be considered unreliable.

## Controllers

The ideal storage controller for ZFS has the following attributes:

- Driver support on major OpenZFS platforms
  - Stability is important.
- High per-port bandwidth
  - PCI Express interface bandwidth divided by the number of ports
- Low cost
  - Support for RAID, Battery Backup Units and hardware write caches is unnecessary.

Marc Bevand's blog post [From 32 to 2 ports: Ideal SATA/SAS Controllers for ZFS & Linux MD RAID](http://blog.zorinaq.com/?e=10) contains an excellent list of storage controllers that meet these criteria. He regularly updates it as newer controllers become available.

### Hardware RAID controllers

Hardware RAID controllers should not be used with ZFS. While ZFS will likely be more reliable than other filesystems on Hardware RAID, it will not be as reliable as it would be on its own.

- Hardware RAID will limit opportunities for ZFS to perform self healing on checksum failures. When ZFS does RAID-Z or mirroring, a checksum failure on one disk can be corrected by treating the disk containing the sector as bad for the purpose of reconstructing the original information. This cannot be done when a RAID controller handles the redundancy unless a duplicate copy is stored by ZFS. If the copies flag is set or the RAID is part of a mirror/raid-z vdev within ZFS then metadata corruption may be repairable.
- Sector size information is not necessarily passed correctly by hardware RAID on RAID 1. Sector size information cannot be passed correctly on RAID 5/6. Hardware RAID 1 is more likely to experience read-modify-write overhead from partial sector writes while Hardware RAID 5/6 will almost certainty suffer from partial stripe writes (i.e. the RAID write hole). ZFS using the disks natively allows it to obtain the sector size information reported by the disks to avoid read-modify-write on sectors, while ZFS avoids partial stripe writes on RAID-Z by design from using copy-on-write.
  - There can be sector alignment problems on ZFS when a drive misreports its sector size. Such drives are typically NAND-flash based solid state drives and older SATA drives from the advanced format (4K sector size) transition before Windows XP EoL occurred. This can be `manually corrected <alignment_shift_ashift>` at vdev creation.
  - It is possible for the RAID header to cause misalignment of sector writes on RAID 1 by starting the array within a sector on an actual drive, such that manual correction of sector alignment at vdev creation does not solve the problem.
- RAID controller failures can require that the controller be replaced with the same model, or in less extreme cases, a model from the same manufacturer. Using ZFS by itself allows any controller to be used.
- If a hardware RAID controller's write cache is used, an additional failure point is introduced that can only be partially mitigated by additional complexity from adding flash to save data in power loss events. The data can still be lost if the battery fails when it is required to survive a power loss event or there is no flash and power is not restored in a timely manner. The loss of the data in the write cache can severely damage anything stored on a RAID array when many outstanding writes are cached. In addition, all writes are stored in the cache rather than just synchronous writes that require a write cache, which is inefficient, and the write cache is relatively small. ZFS allows synchronous writes to be written directly to flash, which should provide similar acceleration to hardware RAID and the ability to accelerate many more in-flight operations.
- Behavior during RAID reconstruction when silent corruption damages data is undefined. There are reports of RAID 5 and 6 arrays being lost during reconstruction when the controller encounters silent corruption. ZFS' checksums allow it to avoid this situation by determining whether enough information exists to reconstruct data. If not, the file is listed as damaged in zpool status and the system administrator has the opportunity to restore it from a backup.
- IO response times will be increased (i.e. reduced performance) whenever the OS blocks on IO operations because the system CPU blocks on a much weaker embedded CPU used in the RAID controller. This lowers IOPS relative to what ZFS could have achieved.
- The controller's firmware is an additional layer of complexity that cannot be inspected by arbitrary third parties. The ZFS source code is open source and can be inspected by anyone.
- If multiple RAID arrays are formed by the same controller and one fails, the identifiers provided by the arrays exposed to the OS might become inconsistent. Giving the drives directly to the OS allows this to be avoided via naming that maps to a unique port or unique drive identifier.
  - e.g. If you have arrays A, B, C and D; array B dies, the interaction between the hardware RAID controller and the OS might rename arrays C and D to look like arrays B and C respectively. This can fault pools verbatim imported from the cachefile.
  - Not all RAID controllers behave this way. This issue has been observed on both Linux and FreeBSD when system administrators used single drive RAID 0 arrays, however. It has also been observed with controllers from different vendors.

One might be inclined to try using single-drive RAID 0 arrays to try to use a RAID controller like a HBA, but this is not recommended for many of the reasons listed for other hardware RAID types. It is best to use a HBA instead of a RAID controller, for both performance and reliability.

## Hard drives

### Sector Size

Historically, all hard drives had 512-byte sectors, with the exception of some SCSI drives that could be modified to support slightly larger sectors. In 2009, the industry migrated from 512-byte sectors to 4096-byte "Advanced Format" sectors. Since Windows XP is not compatible with 4096-byte sectors or drives larger than 2TB, some of the first advanced format drives implemented hacks to maintain Windows XP compatibility.

- The first advanced format drives on the market misreported their sector size as 512-bytes for Windows XP compatibility. As of 2013, it is believed that such hard drives are no longer in production. Advanced format hard drives made during or after this time should report their true physical sector size.
- Drives storing 2TB and smaller might have a jumper that can be set to map all sectors off by 1. This to provide proper alignment for Windows XP, which started its first partition at sector 63. This jumper setting should be off when using such drives with ZFS.

As of 2014, there are still 512-byte and 4096-byte drives on the market, but they are known to properly identify themselves unless behind a USB to SATA controller. Replacing a 512-byte sector drive with a 4096-byte sector drive in a vdev created with 512-byte sector drives will adversely affect performance. Replacing a 4096-byte sector drive with a 512-byte sector drive will have no negative effect on performance.

### Error recovery control

ZFS is said to be able to use cheap drives. This was true when it was introduced and hard drives supported error recovery control. Since ZFS' introduction, error recovery control has been removed from low-end drives from certain manufacturers, most notably Western Digital. Consistent performance requires hard drives that support error recovery control.

#### Background

Hard drives store data using small polarized regions on a magnetic surface. Reading from and/or writing to this surface poses a few reliability problems. One is that imperfections in the surface can corrupt bits. Another is that vibrations can cause drive heads to miss their targets. Consequently, hard drive sectors are composed of three regions:

- A sector number
- The actual data
- ECC

The sector number and ECC enables hard drives to detect and respond to such events. When either event occurs during a read, hard drives will retry the read many times until they either succeed or conclude that the data cannot be read. The latter case can take a substantial amount of time and consequently, IO to the drive will stall.

Enterprise hard drives and some consumer hard drives implement a feature called Time-Limited Error Recovery (TLER) by Western Digital, Error Recovery Control (ERC) by Seagate, and Command Completion Time Limit by Hitachi and Samsung, which permits the time drives are willing to spend on such events to be limited by the system administrator.

Drives that lack such functionality can be expected to have arbitrarily high limits. Several minutes is not impossible. Drives with this functionality typically default to 7 seconds. ZFS does not currently adjust this setting on drives. However, it is advisable to write a script to set the error recovery time to a low value, such as 0.1 seconds until ZFS is modified to control it. This must be done on every boot.

### SMR vs CMR

Shingled Magnetic Recording (SMR) drives overlap adjacent data tracks to increase areal density. Drive-managed SMR (DM-SMR) disks hide this behind the normal block interface, which can trigger severe write-amplification stalls during RAIDZ/mirror resilver, scrub, and `zfs send`/`receive` workloads. DM-SMR drives are therefore not recommended for ZFS pools. Conventional Magnetic Recording (CMR, often listed as PMR, non-shingled, or non-SMR) drives write tracks without overlap and should be preferred for any redundant pool.

The recording technology is frequently not stated in the model number, so verify the exact model with the manufacturer. If unspecified, search for its full model number with `SMR`, `DM-SMR`, `CMR`, `PMR`, `non-shingled`, or `non-SMR` and confirm it using multiple independent sources.

### RPM Speeds

High RPM drives have lower seek times, which is historically regarded as being desirable. They increase cost and sacrifice storage density in order to achieve what is typically no more than a factor of 6 improvement over their lower RPM counterparts.

To provide some numbers, a 15k RPM drive from a major manufacturer is rated for 3.4 millisecond average read and 3.9 millisecond average write. Presumably, this number assumes that the target sector is at most half the number of drive tracks away from the head and half the disk away. Being even further away is worst-case 2 times slower. Manufacturer numbers for 7200 RPM drives are not available, but they average 13 to 16 milliseconds in empirical measurements. 5400 RPM drives can be expected to be slower.

ARC and ZIL are able to mitigate much of the benefit of lower seek times. Far larger increases in IOPS performance can be obtained by adding additional RAM for ARC, L2ARC devices and SLOG devices. Even higher increases in performance can be obtained by replacing hard drives with solid state storage entirely. Such things are typically more cost effective than high RPM drives when considering IOPS.

### Command Queuing

Drives with command queues are able to reorder IO operations to increase IOPS. This is called Native Command Queuing on SATA and Tagged Command Queuing on PATA/SCSI/SAS. ZFS stores objects in metaslabs and it can use several metaslabs at any given time. Consequently, ZFS is not only designed to take advantage of command queuing, but good ZFS performance requires command queuing. Almost all drives manufactured within the past 10 years can be expected to support command queuing. The exceptions are:

- Consumer PATA/IDE drives
- First generation SATA drives, which used IDE to SATA translation chips, from 2003 to 2004.
- SATA drives operating under IDE emulation that was configured in the system BIOS.

Each OpenZFS system has different methods for checking whether command queuing is supported. On Linux, `hdparm -I /path/to/device \| grep Queue` is used. On FreeBSD, `camcontrol identify $DEVICE` is used.

## NAND Flash SSDs

As of 2014, Solid state storage is dominated by NAND-flash and most articles on solid state storage focus on it exclusively. As of 2014, the most popular form of flash storage used with ZFS involve drives with SATA interfaces. Enterprise models with SAS interfaces are beginning to become available.

As of 2017, Solid state storage using NAND-flash with PCI-E interfaces are widely available on the market. They are predominantly enterprise drives that utilize a NVMe interface that has lower overhead than the ATA used in SATA or SCSI used in SAS. There is also an interface known as M.2 that is primarily used by consumer SSDs, although not necessarily limited to them. It can provide electrical connectivity for multiple buses, such as SATA, PCI-E and USB. M.2 SSDs appear to use either SATA or NVME.

### NVMe low level formatting

Many NVMe SSDs support both 512-byte sectors and 4096-byte sectors. They often ship with 512-byte sectors, which are less performant than 4096-byte sectors. Some also support metadata for T10/DIF CRC to try to improve reliability, although this is unnecessary with ZFS.

NVMe drives should be [formatted](https://filers.blogspot.com/2018/12/how-to-format-nvme-drive.html) to use 4096-byte sectors without metadata prior to being given to ZFS for best performance unless they indicate that 512-byte sectors are as performant as 4096-byte sectors, although this is unlikely. Lower numbers in the Rel_Perf of Supported LBA Sizes from `smartctl -a /dev/$device_namespace` (for example `smartctl -a /dev/nvme1n1`) indicate higher performance low level formats, with 0 being the best. The current formatting will be marked by a plus sign under the format Fmt.

You may format a drive using `nvme format /dev/nvme1n1 -l $ID`. The \$ID corresponds to the Id field value from the Supported LBA Sizes SMART information.

### Power Failure Protection

#### Background

On-flash data structures are highly complex and traditionally have been highly vulnerable to corruption. In the past, such corruption would result in the loss of \*all\* drive data and an event such as a PSU failure could result in multiple drives simultaneously failing. Since the drive firmware is not available for review, the traditional conclusion was that all drives that lack hardware features to avoid power failure events cannot be trusted, which was found to be the case multiple times in the past[^1][^2][^3]. Discussion of power failures bricking NAND flash SSDs appears to have vanished from literature following the year 2015. SSD manufacturers now claim that firmware power loss protection is robust enough to provide equivalent protection to hardware power loss protection. [Kingston is one example](https://www.kingston.com/us/solutions/servers-data-centers/ssd-power-loss-protection). Firmware power loss protection is used to guarantee the protection of flushed data and the drives’ own metadata, which is all that filesystems such as ZFS need.

However, those that either need or want strong guarantees that firmware bugs are unlikely to be able to brick drives following power loss events should continue to use drives that provide hardware power loss protection. The basic concept behind how hardware power failure protection works has been [documented by Intel](https://www.intel.com/content/dam/www/public/us/en/documents/technology-briefs/ssd-power-loss-imminent-technology-brief.pdf) for those who wish to read about the details. As of 2020, use of hardware power loss protection is now a feature solely of enterprise SSDs that attempt to protect unflushed data in addition to drive metadata and flushed data. This additional protection beyond protecting flushed data and the drive metadata provides no additional benefit to ZFS, but it does not hurt it.

It should also be noted that drives in data centers and laptops are unlikely to experience power loss events, reducing the usefulness of hardware power loss protection. This is especially the case in datacenters where redundant power, UPS power and the use of IPMI to do forced reboots should prevent most drives from experiencing power loss events.

Lists of drives that provide hardware power loss protection are maintained below for those who need/want it. Since ZFS, like other filesystems, only requires power failure protection for flushed data and drive metadata, older drives that only protect these things are included on the lists.

#### NVMe drives with power failure protection

A non-exhaustive list of NVMe drives with power failure protection is as follows:

- Intel 750
- Intel DC P3500/P3600/P3608/P3700
- Kingston DC1000B (M.2 2280 form factor, fits into most laptops)
- Micron 7300/7400/7450 PRO/MAX
- Samsung PM963 (M.2 form factor)
- Samsung PM1725/PM1725a
- Samsung XS1715
- Toshiba ZD6300
- Seagate Nytro 5000 M.2 (XP1920LE30002 tested; **read notes below before buying**)
  - Inexpensive 22110 M.2 enterprise drive using consumer MLC that is optimized for read mostly workloads. It is not a good choice for a SLOG device, which is a write mostly workload.
  - The [manual](https://www.seagate.com/www-content/support-content/enterprise-storage/solid-state-drives/nytro-5000/_shared/docs/nytro-5000-mp2-pm-100810195d.pdf) for this drive specifies airflow requirements. If the drive does not receive sufficient airflow from case fans, it will overheat at idle. Its thermal throttling will severely degrade performance such that write throughput performance will be limited to 1/10 of the specification and read latencies will reach several hundred milliseconds. Under continuous load, the device will continue to become hotter until it suffers a "degraded reliability" event where all data on at least one NVMe namespace is lost. The NVMe namespace is then unusable until a secure erase is done. Even with sufficient airflow under normal circumstances, data loss is possible under load following the failure of fans in an enterprise environment. Anyone deploying this into production in an enterprise environment should be mindful of this failure mode.
  - Those who wish to use this drive in a low airflow situation can workaround this failure mode by placing a passive heatsink such as [this](https://smile.amazon.com/gp/product/B07BDKN3XV) on the NAND flash controller. It is the chip under the sticker closest to the capacitors. This was tested by placing the heatsink over the sticker (as removing it was considered undesirable). The heatsink will prevent the drive from overheating to the point of data loss, but it will not fully alleviate the overheating situation under load without active airflow. A scrub will cause it to overheat after a few hundred gigabytes are read. However, the thermal throttling will quickly cool the drive from 76 degrees Celsius to 74 degrees Celsius, restoring performance.
    - It might be possible to use the heatsink in an enterprise environment to provide protection against data loss following fan failures. However, this was not evaluated. Furthermore, operating temperatures for consumer NAND flash should be at or above 40 degrees Celsius for long term data integrity. Therefore, the use of a heatsink to provide protection against data loss following fan failures in an enterprise environment should be evaluated before deploying drives into production to ensure that the drive is not overcooled.

#### SAS drives with power failure protection

A non-exhaustive list of SAS drives with power failure protection is as follows:

- Samsung PM1633/PM1633a
- Samsung SM1625
- Samsung PM853T
- Toshiba PX05SHB\*\*\*/PX04SHB\*\*\*/PX04SHQ\*\*\*
- Toshiba PX05SLB\*\*\*/PX04SLB\*\*\*/PX04SLQ\*\*\*
- Toshiba PX05SMB\*\*\*/PX04SMB\*\*\*/PX04SMQ\*\*\*
- Toshiba PX05SRB\*\*\*/PX04SRB\*\*\*/PX04SRQ\*\*\*
- Toshiba PX05SVB\*\*\*/PX04SVB\*\*\*/PX04SVQ\*\*\*

#### SATA drives with power failure protection

A non-exhaustive list of SATA drives with power failure protection is as follows:

- Crucial MX100/MX200/MX300
- Crucial M500/M550/M600
- Intel 320
  - Early reports claimed that the 330 and 335 had power failure protection too, [but they do not](https://engineering.nordeus.com/power-failure-testing-with-ssds).
- Intel 710
- Intel 730
- Intel DC S3500/S3510/S3610/S3700/S3710
- Kingston DC500R/DC500M
- Micron 5210 Ion
  - First QLC drive on the list. High capacity with a low price per gigabyte.
- Samsung PM863/PM863a
- Samsung SM843T (do not confuse with SM843)
- Samsung SM863/SM863a
- Samsung 845DC Evo
- Samsung 845DC Pro
  - [High sustained write IOPS](http://www.anandtech.com/show/8319/samsung-ssd-845dc-evopro-preview-exploring-worstcase-iops/5)
- Toshiba HK4E/HK3E2
- Toshiba HK4R/HK3R2/HK3R

#### Criteria/process for inclusion into these lists

These lists have been compiled on a volunteer basis by OpenZFS contributors (mainly Richard Yao) from trustworthy sources of information. The lists are intended to be vendor neutral and are not intended to benefit any particular manufacturer. Any perceived bias toward any manufacturer is caused by a lack of awareness and a lack of time to research additional options. Confirmation of the presence of adequate power loss protection by a reliable source is the only requirement for inclusion into this list. Adequate power loss protection means that the drive must protect both its own internal metadata and all flushed data. Protection of unflushed data is irrelevant and therefore not a requirement. ZFS only expects storage to protect flushed data. Consequently, solid state drives whose power loss protection only protects flushed data is sufficient for ZFS to ensure that data remains safe.

Anyone who believes an unlisted drive to provide adequate power failure protection may contact the `mailing_lists` with a request for inclusion and substantiation for the claim that power failure protection is provided. Examples of substantiation include pictures of drive internals showing the presence of capacitors, statements by well regarded independent review sites such as Anandtech and manufacturer specification sheets. The latter are accepted on the honor system until a manufacturer is found to misstate reality on the protection of the drives' own internal metadata structures and/or the protection of flushed data. Thus far, all manufacturers have been honest.

### Flash pages

The smallest unit on a NAND chip that can be written is a flash page. The first NAND-flash SSDs on the market had 4096-byte pages. Further complicating matters is that the the page size has been doubled twice since then. NAND flash SSDs **should** report these pages as being sectors, but so far, all of them incorrectly report 512-byte sectors for Windows XP compatibility. The consequence is that we have a similar situation to what we had with early advanced format hard drives.

As of 2014, most NAND-flash SSDs on the market have 8192-byte page sizes. However, models using 128-Gbit NAND from certain manufacturers have a 16384-byte page size. Maximum performance requires that vdevs be created with correct ashift values (13 for 8192-byte and 14 for 16384-byte). However, not all OpenZFS platforms support this. The Linux port supports ashift=13, while others are limited to ashift=12 (4096-byte).

As of 2017, NAND-flash SSDs are tuned for 4096-byte IOs. Matching the flash page size is unnecessary and ashift=12 is usually the correct choice. Public documentation on flash page size is also nearly non-existent.

### ATA TRIM / SCSI UNMAP

It should be noted that this is a separate case from discard on zvols or hole punching on filesystems. Those work regardless of whether ATA TRIM / SCSI UNMAP is sent to the actual block devices.

#### ATA TRIM Performance Issues

The ATA TRIM command in SATA 3.0 and earlier is a non-queued command. Issuing a TRIM command on a SATA drive conforming to SATA 3.0 or earlier will cause the drive to drain its IO queue and stop servicing requests until it finishes, which hurts performance. SATA 3.1 removed this limitation, but very few SATA drives on the market are conformant to SATA 3.1 and it is difficult to distinguish them from SATA 3.0 drives. At the same time, SCSI UNMAP has no such problems.

## Optane / 3D XPoint SSDs

These are SSDs with far better latencies and write endurance than NAND flash SSDs. They are byte addressable, such that ashift=9 is fine for use on them. Unlike NAND flash SSDs, they do not require any special power failure protection circuitry for reliability. There is also no need to run TRIM on them. However, they cost more per GB than NAND flash (as of 2020). The enterprise models make excellent SLOG devices.

Note that Intel wound down the Optane business in 2022, so these are no longer manufactured. They remain excellent if you already own them or can source them, but for new builds the practical alternative is an enterprise NAND flash SSD with power failure protection — see `nand_flash_ssds`.

Here is a list of models that are known to perform well:

- [Intel DC P4800X](https://www.servethehome.com/intel-optane-hands-on-real-world-benchmark-and-test-results/)
- [Intel DC P4801X](https://www.servethehome.com/intel-optane-dc-p4801x-review-100gb-m-2-nvme-ssd-log-option/)
- [Intel DC P1600X](https://www.servethehome.com/intel-optane-p1600x-small-capacity-ssd-for-boot-launched/)

Note that SLOG devices rarely have more than 4GB in use at any given time, so the smaller sized devices are generally the best choice in terms of cost, with larger sizes giving no benefit. Larger sizes could be a good choice for other vdev types, depending on performance needs and cost considerations.

## Power

Ensuring that computers are properly grounded is highly recommended. There have been cases in user homes where machines experienced random failures when plugged into power receptacles that had open grounds (i.e. no ground wire at all). This can cause random failures on any computer system, whether it uses ZFS or not.

Power should also be relatively stable. Large dips in voltages from brownouts are preferably avoided through the use of UPS units or line conditioners. Systems subject to unstable power that do not outright shutdown can exhibit undefined behavior. PSUs with longer hold-up times should be able to provide partial protection against this, but hold up times are often undocumented and are not a substitute for a UPS or line conditioner.

### PWR_OK signal

PSUs are supposed to deassert a PWR_OK signal to indicate that provided voltages are no longer within the rated specification. This should force an immediate shutdown. However, the system clock of a developer workstation was observed to significantly deviate from the expected value during a series of ~1 second brown outs. This machine did not use a UPS at the time. However, the PWR_OK mechanism should have protected against this. The observation of the PWR_OK signal failing to force a shutdown with adverse consequences (to the system clock in this case) suggests that the PWR_OK mechanism is not a strict guarantee.

### PSU Hold-up Times

A PSU hold-up time is the amount of time that a PSU can continue to output power at maximum output within standard voltage tolerances following the loss of input power. This is important for supporting UPS units because [the transfer time](https://www.sunpower-uk.com/glossary/what-is-transfer-time/) taken by a standard UPS to supply power from its battery can leave machines without power for "5-12 ms". [Intel's ATX Power Supply design guide](https://paginas.fe.up.pt/~asousa/pc-info/atxps09_atx_pc_pow_supply.pdf) specifies a hold up time of 17 milliseconds at maximum continuous output. The hold-up time is a inverse function of how much power is being output by the PSU, with lower power output increasing holdup times.

Capacitor aging in PSUs will lower the hold-up time below what it was when new, which could cause reliability issues as equipment ages. Machines using substandard PSUs with hold-up times below the specification therefore require higher end UPS units for protection to ensure that the transfer time does not exceed the hold-up time. A hold-up time below the transfer time during a transfer to battery power can cause undefined behavior should the PWR_OK signal not become deasserted to force the machine to power off.

If in doubt, use a double conversion UPS unit. Double conversion UPS units always run off the battery, such that the transfer time is 0. This is unless they are high efficiency models that are hybrids between standard UPS units and double conversion UPS units, although these are reported to have much lower transfer times than standard PSUs. You could also contact your PSU manufacturer for the hold up time specification, but if reliability for years is a requirement, you should use a higher end UPS with a low transfer time.

Note that double conversion units are at most 94% efficient unless they support a high efficiency mode, which adds latency to the time to transition to battery power.

### UPS batteries

The lead acid batteries in UPS units generally need to be replaced regularly to ensure that they provide power during power outages. For home systems, this is every 3 to 5 years, although this varies with temperature[^4]. For enterprise systems, contact your vendor.

**Footnotes**

[^1]: \<http://lkcl.net/reports/ssd_analysis.html\>

[^2]: \<https://www.usenix.org/system/files/conference/fast13/fast13-final80.pdf\>

[^3]: \<https://engineering.nordeus.com/power-failure-testing-with-ssds\>

[^4]: \<https://www.apc.com/us/en/faqs/FA158934/\>

---

<!-- source: openzfs-docs/Performance and Tuning/Workload Tuning.rst -->

# Workload Tuning

Below are tips for various workloads.

<div class="contents" data-local="">

Table of Contents

</div>

## Basic concepts

Descriptions of ZFS internals that have an effect on application performance follow.

### Adaptive Replacement Cache

See `Caching and Auxiliary Devices </Basic Concepts/Pool Structure/Caching>` for how the ARC relates to L2ARC, SLOG and special vdevs, and when each is worth adding.

For decades, operating systems have used RAM as a cache to avoid the necessity of waiting on disk IO, which is extremely slow. This concept is called page replacement. Until ZFS, virtually all filesystems used the Least Recently Used (LRU) page replacement algorithm in which the least recently used pages are the first to be replaced. Unfortunately, the LRU algorithm is vulnerable to cache flushes, where a brief change in workload that occurs occasionally removes all frequently used data from cache. The Adaptive Replacement Cache (ARC) algorithm was implemented in ZFS to replace LRU. It solves this problem by maintaining four lists:

1.  A list for recently cached entries.
2.  A list for recently cached entries that have been accessed more than once.
3.  A list for entries evicted from \#1.
4.  A list of entries evicited from \#2.

Data is evicted from the first list while an effort is made to keep data in the second list. In this way, ARC is able to outperform LRU by providing a superior hit rate.

In addition, a dedicated cache device (typically a SSD) can be added to the pool, with `zpool add POOLNAME cache DEVICENAME`. The cache device is managed by the L2ARC, which scans entries that are next to be evicted and writes them to the cache device. The data stored in ARC and L2ARC can be controlled via the `primarycache` and `secondarycache` zfs properties respectively, which can be set on both zvols and datasets. Possible settings are `all`, `none` and `metadata`. It is possible to improve performance when a zvol or dataset hosts an application that does its own caching by caching only metadata. One example would be a virtual machine using ZFS. Another would be a database system which manages its own cache (Oracle for instance). PostgreSQL, by contrast, depends on the OS-level file cache for the majority of cache.

### Alignment Shift (ashift)

Top-level vdevs contain an internal property called ashift, which stands for alignment shift. It is set at vdev creation and it is immutable. It can be read using the `zdb` command. It is calculated as the maximum base 2 logarithm of the physical sector size of any child vdev and it alters the disk format such that writes are always done according to it. This makes 2^ashift the smallest possible IO on a vdev. Configuring ashift correctly is important because partial sector writes incur a penalty where the sector must be read into a buffer before it can be written. ZFS makes the implicit assumption that the sector size reported by drives is correct and calculates ashift based on that.

In an ideal world, physical sector size is always reported correctly and therefore, this requires no attention. Unfortunately, this is not the case. The sector size on all storage devices was 512-bytes prior to the creation of flash-based solid state drives. Some operating systems, such as Windows XP, were written under this assumption and will not function when drives report a different sector size.

Flash-based solid state drives came to market around 2007. These devices report 512-byte sectors, but the actual flash pages, which roughly correspond to sectors, are never 512-bytes. The early models used 4096-byte pages while the newer models have moved to an 8192-byte page. In addition, "Advanced Format" hard drives have been created which also use a 4096-byte sector size. Partial page writes suffer from similar performance degradation as partial sector writes. In some cases, the design of NAND-flash makes the performance degradation even worse, but that is beyond the scope of this description.

Reporting the correct sector sizes is the responsibility of the block device layer. Since many devices misreport their sector sizes and ZFS relies on the block device layer for this information, each platform has developed different workarounds. The platform-specific methods are as follows:

- [sd.conf](http://wiki.illumos.org/display/illumos/ZFS+and+Advanced+Format+disks#ZFSandAdvancedFormatdisks-OverridingthePhysicalBlockSize) on illumos
- [gnop(8)](https://www.freebsd.org/cgi/man.cgi?query=gnop&sektion=8&manpath=FreeBSD+10.2-RELEASE) on FreeBSD; see for example [FreeBSD on 4K sector drives](http://web.archive.org/web/20151022020605/http://ivoras.sharanet.org/blog/tree/2011-01-01.freebsd-on-4k-sector-drives.html) (2011-01-01)
- `ashift= <advanced-format-disks>` on ZFS on Linux
- -o ashift= also works with both MacZFS (pool version 8) and ZFS-OSX (pool version 5000).

-o ashift= is convenient, but it is flawed in that the creation of pools containing top level vdevs that have multiple optimal sector sizes require the use of multiple commands. [A newer syntax](http://www.listbox.com/member/archive/182191/2013/07/search/YXNoaWZ0/sort/time_rev/page/2/entry/16:58/20130709002459:82E21654-E84F-11E2-A0FF-F6B47351D2F5/) that will rely on the actual sector sizes has been discussed as a cross platform replacement and will likely be implemented in the future.

In addition, there is a [database of drives known to misreport sector sizes](https://github.com/openzfs/zfs/blob/master/cmd/zpool/os/linux/zpool_vdev_os.c#L98) to the ZFS on Linux project. It is used to automatically adjust ashift without the assistance of the system administrator. This approach is unable to fully compensate for misreported sector sizes whenever drive identifiers are used ambiguously (e.g. virtual machines, iSCSI LUNs, some rare SSDs), but it does a great amount of good. The format is roughly compatible with illumos' sd.conf and it is expected that other implementations will integrate the database in future releases. Strictly speaking, this database does not belong in ZFS, but the difficulty of patching the Linux kernel (especially older ones) necessitated that this be implemented in ZFS itself for Linux. The same is true for MacZFS. However, FreeBSD and illumos are both able to implement this in the correct layer.

### Compression

Internally, ZFS allocates data using multiples of the device's sector size, typically either 512 bytes or 4KB (see above). When compression is enabled, a smaller number of sectors can be allocated for each block. The uncompressed block size is set by the `recordsize` (defaults to 128KB) or `volblocksize` (defaults to 16KB since v2.2) property (for filesystems vs volumes).

The following compression algorithms are available:

- LZ4
  - New algorithm added after feature flags were created. It is significantly superior to LZJB in all metrics tested. It is [new default compression algorithm](https://github.com/illumos/illumos-gate/commit/db1741f555ec79def5e9846e6bfd132248514ffe) (compression=on) in OpenZFS. It is available on all platforms as of 2020.
- LZJB
  - Original default compression algorithm (compression=on) for ZFS. It was created to satisfy the desire for a compression algorithm suitable for use in filesystems. Specifically, that it provides fair compression, has a high compression speed, has a high decompression speed and detects incompressible data quickly.
- GZIP (1 through 9)
  - Classic Lempel-Ziv implementation. It provides high compression, but it often makes IO CPU-bound.
- ZLE (Zero Length Encoding)
  - A very simple algorithm that only compresses zeroes.
- ZSTD (Zstandard)
  - Zstandard is a modern, high performance, general compression algorithm which provides similar or better compression levels to GZIP, but with much better performance. Zstandard offers a very wide range of performance/compression trade-off, and is backed by an extremely fast decoder. It is available from [OpenZFS 2.0 version](https://github.com/openzfs/zfs/pull/10278).

If you want to use compression and are uncertain which to use, use LZ4. It averages a 2.1:1 compression ratio while gzip-1 averages 2.7:1, but gzip is much slower. Both figures are obtained from [testing by the LZ4 project](https://github.com/lz4/lz4) on the Silesia corpus. The greater compression ratio of gzip is usually only worthwhile for rarely accessed data.

### RAID-Z stripe width

Choose a RAID-Z stripe width based on your IOPS needs and the amount of space you are willing to devote to parity information. If you need more IOPS, use fewer disks per stripe. If you need more usable space, use more disks per stripe. Trying to optimize your RAID-Z stripe width based on exact numbers is irrelevant in nearly all cases. See this [blog post](https://www.delphix.com/blog/delphix-engineering/zfs-raidz-stripe-width-or-how-i-learned-stop-worrying-and-love-raidz/) for more details.

### Dataset recordsize

ZFS datasets use an internal recordsize of 128KB by default. The dataset recordsize is the basic unit of data used for internal copy-on-write on files. Partial record writes require that data be read from either ARC (cheap) or disk (expensive). recordsize can be set to any power of 2 from 512 bytes to 1 megabyte. Software that writes in fixed record sizes (e.g. databases) will benefit from the use of a matching recordsize.

Changing the recordsize on a dataset will only take effect for new files. If you change the recordsize because your application should perform better with a different one, you will need to recreate its files. A cp followed by a mv on each file is sufficient. Alternatively, send/recv should recreate the files with the correct recordsize when a full receive is done.

#### Larger record sizes

Record sizes of up to 16M are supported with the large_blocks pool feature, which is enabled by default on new pools on systems that support it.

Record sizes larger than 1M were disabled by default before openZFS v2.2, unless the zfs_max_recordsize kernel module parameter was set to allow sizes higher than 1M.

\`zfs send\` operations must specify -L to ensure that larger than 128KB blocks are sent and the receiving pools must support the large_blocks feature.

### zvol volblocksize

Zvols have a `volblocksize` property that is analogous to `recordsize`. Current default (16KB since v2.2) balances the metadata overhead, compression opportunities and decent space efficiency on majority of pool configurations due to 4KB disk physical block rounding (especially on RAIDZ and DRAID), while incurring some write amplification on guest FSes that run with smaller block sizes[^1].

Users are advised to test their scenarios and see whether the `volblocksize` needs to be changed to favor one or the other:

- sector alignment of guest FS is crucial
- most of guest FSes use default block size of 4-8KB, so:
  - Larger `volblocksize` can help with mostly sequential workloads and will gain a compression efficiency
  - Smaller `volblocksize` can help with random workloads and minimize IO amplification, but will use more metadata (e.g. more small IOs will be generated by ZFS) and may have worse space efficiency (especially on RAIDZ and DRAID)
  - It's meaningless to set `volblocksize` less than guest FS's block size or `ashift <alignment_shift_ashift>`
  - See `Dataset recordsize <dataset_recordsize>` for additional information

### Deduplication

See `Deduplication </Basic Concepts/Data Storage/Deduplication>` for the operational side, including the `dedup_table_quota` and `zpool ddtprune` mechanisms for keeping the table bounded, and dedicated dedup vdevs.

Deduplication uses an on-disk hash table, using [extensible hashing](http://en.wikipedia.org/wiki/Extensible_hashing) as implemented in the ZAP (ZFS Attribute Processor). Each cached entry uses slightly more than 320 bytes of memory. The DDT code relies on ARC for caching the DDT entries, such that there is no double caching or internal fragmentation from the kernel memory allocator. Each pool has a global deduplication table shared across all datasets and zvols on which deduplication is enabled. Each entry in the hash table is a record of a unique block in the pool. (Where the block size is set by the `recordsize` or `volblocksize` properties.)

The hash table (also known as the DDT or DeDup Table) must be accessed for every dedup-able block that is written or freed (regardless of whether it has multiple references). If there is insufficient memory for the DDT to be cached in memory, each cache miss will require reading a random block from disk, resulting in poor performance. For example, if operating on a single 7200RPM drive that can do 100 io/s, uncached DDT reads would limit overall write throughput to 100 blocks per second, or 400KB/s with 4KB blocks.

The consequence is that sufficient memory to store deduplication data is required for good performance. The deduplication data is considered metadata and therefore can be cached if the `primarycache` or `secondarycache` properties are set to `metadata`. In addition, the deduplication table will compete with other metadata for metadata storage, which can have a negative effect on performance. Simulation of the number of deduplication table entries needed for a given pool can be done using the `-S` option to zdb, which constructs a DDT for the data already in the pool and reports the ratio you would have obtained. (`-D` displays the DDT that already exists, if dedup is enabled.) Then a simple multiplication by 320-bytes can be done to get the approximate memory requirements. Alternatively, you can estimate an upper bound on the number of unique blocks by dividing the amount of storage you plan to use on each dataset (taking into account that partial records each count as a full recordsize for the purposes of deduplication) by the recordsize and each zvol by the volblocksize, summing and then multiplying by 320-bytes.

### Metaslab Allocator

ZFS top level vdevs are divided into metaslabs from which blocks can be independently allocated to allow for concurrent IOs to perform allocations without blocking one another.

By default, the selection of a metaslab is biased toward lower LBAs to improve performance of spinning disks, but this does not make sense on solid state media. This behavior can be adjusted globally by setting the ZFS module's global metaslab_lba_weighting_enabled tuanble to 0. This tunable is only advisable on systems that only use solid state media for pools.

The metaslab allocator will allocate blocks on a first-fit basis when a metaslab has more than or equal to 4 percent free space and a best-fit basis when a metaslab has less than 4 percent free space. The former is much faster than the latter, but it is not possible to tell when this behavior occurs from the pool's free space. However, the command `zdb -mmm $POOLNAME` will provide this information.

### Pool Geometry

If small random IOPS are of primary importance, mirrored vdevs will outperform raidz vdevs. Read IOPS on mirrors will scale with the number of drives in each mirror while raidz vdevs will each be limited to the IOPS of the slowest drive.

If sequential writes are of primary importance, raidz will outperform mirrored vdevs. Sequential write throughput increases linearly with the number of data disks in raidz while writes are limited to the slowest drive in mirrored vdevs. Sequential read performance should be roughly the same on each.

Both IOPS and throughput will increase by the respective sums of the IOPS and throughput of each top level vdev, regardless of whether they are raidz or mirrors.

### Whole Disks versus Partitions

ZFS will behave differently on different platforms when given a whole disk.

On illumos, ZFS attempts to enable the write cache on a whole disk. The illumos UFS driver cannot ensure integrity with the write cache enabled, so by default Sun/Solaris systems using UFS file system for boot were shipped with drive write cache disabled (long ago, when Sun was still an independent company). For safety on illumos, if ZFS is not given the whole disk, it could be shared with UFS and thus it is not appropriate for ZFS to enable write cache. In this case, the write cache setting is not changed and will remain as-is. Today, most vendors ship drives with write cache enabled by default.

On Linux, the Linux IO elevator is largely redundant given that ZFS has its own IO elevator.

ZFS will also create a GPT partition table own partitions when given a whole disk under illumos on x86/amd64 and on Linux. This is mainly to make booting through UEFI possible because UEFI requires a small FAT partition to be able to boot the system. The ZFS driver will be able to tell the difference between whether the pool had been given the entire disk or not via the whole_disk field in the label.

This is not done on FreeBSD. Pools created by FreeBSD will always have the whole_disk field set to true, such that a pool imported on another platform that was created on FreeBSD will always be treated as the whole disks were given to ZFS.

## OS/distro-specific recommendations

### Linux

#### init_on_alloc

Some Linux distributions (at least Debian, Ubuntu) enable `init_on_alloc` option as security precaution by default. This option can help to[^2]:

> prevent possible information leaks and make control-flow bugs that depend on uninitialized values more deterministic.

Unfortunately, it can lower ARC throughput considerably (see [bug](https://github.com/openzfs/zfs/issues/9910)).

If you're ready to cope with these security risks[^3], you may disable it by setting `init_on_alloc=0` in the GRUB kernel boot parameters.

## General recommendations

### Alignment shift

Make sure that you create your pools such that the vdevs have the correct alignment shift for your storage device's size. if dealing with flash media, this is going to be either 12 (4K sectors) or 13 (8K sectors). For SSD ephemeral storage on Amazon EC2, the proper setting is 12.

### Atime Updates

Set either relatime=on or atime=off to minimize IOs used to update access time stamps. For backward compatibility with a small percentage of software that supports it, relatime is preferred when available and should be set on your entire pool. atime=off should be used more selectively.

### Free Space

Keep pool free space above 10% to avoid many metaslabs from reaching the 4% free space threshold to switch from first-fit to best-fit allocation strategies. When the threshold is hit, the `metaslab_allocator` becomes very CPU intensive in an attempt to protect itself from fragmentation. This reduces IOPS, especially as more metaslabs reach the 4% threshold.

The recommendation is 10% rather than 5% because metaslabs selection considers both location and free space unless the global metaslab_lba_weighting_enabled tunable is set to 0. When that tunable is 0, ZFS will consider only free space, so the expense of the best-fit allocator can be avoided by keeping free space above 5%. That setting should only be used on systems with pools that consist of solid state drives because it will reduce sequential IO performance on mechanical disks.

### LZ4 compression

Since OpenZFS 2.2.0 `compression` defaults to `on`, which selects LZ4 on any pool with the `lz4_compress` feature enabled, so there is usually nothing to do. On pools created under older releases, or where compression was explicitly disabled, set compression=lz4 (or `on`) on the pools' root datasets so that all datasets inherit it unless you have a reason not to enable it. Userland tests of LZ4 compression of incompressible data in a single thread has shown that it can process 10GB/sec, so it is unlikely to be a bottleneck even on incompressible data. Furthermore, incompressible data will be stored without compression such that reads of incompressible data with compression enabled will not be subject to decompression. Writes are so fast that in-compressible data is unlikely to see a performance penalty from the use of LZ4 compression. The reduction in IO from LZ4 will typically be a performance win.

Note that larger record sizes will increase compression ratios on compressible data by allowing compression algorithms to process more data at a time.

### NVMe low level formatting

See `nvme_low_level_formatting`.

### Pool Geometry

Do not put more than ~16 disks in raidz. The rebuild times on mechanical disks will be excessive when the pool is full.

### Synchronous I/O

If your workload involves fsync or O_SYNC and your pool is backed by mechanical storage, consider adding one or more SLOG devices. Pools that have multiple SLOG devices will distribute ZIL operations across them. Optane / 3D XPoint SSDs remain the best SLOG devices, but they are no longer manufactured — see `optane_3d_xpoint_ssds`. If an Optane / 3D XPoint SSD is an option, the rest of this section on synchronous I/O need not be read. If Optane / 3D XPoint SSDs is not an option, see `nand_flash_ssds` for suggestions for NAND flash SSDs and also read the information below.

To ensure maximum ZIL performance on NAND flash SSD-based SLOG devices, you should also overprovison spare area to increase IOPS[^4]. Only about 4GB is needed, so the rest can be left as overprovisioned storage. The choice of 4GB is somewhat arbitrary. Most systems do not write anything close to 4GB to ZIL between transaction group commits, so overprovisioning all storage beyond the 4GB partition should be alright. If a workload needs more, then make it no more than the maximum ARC size. Even under extreme workloads, ZFS will not benefit from more SLOG storage than the maximum ARC size. That is half of system memory on Linux and 3/4 of system memory on illumos.

#### Overprovisioning by secure erase and partition table trick

You can do this with a mix of a secure erase and a partition table trick, such as the following:

1.  Run a secure erase on the NAND-flash SSD.
2.  Create a partition table on the NAND-flash SSD.
3.  Create a 4GB partition.
4.  Give the partition to ZFS to use as a log device.

If using the secure erase and partition table trick, do *not* use the unpartitioned space for other things, even temporarily. That will reduce or eliminate the overprovisioning by marking pages as dirty.

Alternatively, some devices allow you to change the sizes that they report.This would also work, although a secure erase should be done prior to changing the reported size to ensure that the SSD recognizes the additional spare area. Changing the reported size can be done on drives that support it with \`hdparm -N \` on systems that have laptop-mode-tools.

#### NVMe overprovisioning

On NVMe, you can use namespaces to achieve overprovisioning:

1.  Do a sanitize command as a precaution to ensure the device is completely clean.
2.  Delete the default namespace.
3.  Create a new namespace of size 4GB.
4.  Give the namespace to ZFS to use as a log device. e.g. zfs add tank log /dev/nvme1n1

### Whole disks

Whole disks should be given to ZFS rather than partitions. If you must use a partition, make certain that the partition is properly aligned to avoid read-modify-write overhead. See the section on `Alignment Shift (ashift) <alignment_shift_ashift>` for a description of proper alignment. Also, see the section on `Whole Disks versus Partitions <whole_disks_versus_partitions>` for a description of changes in ZFS behavior when operating on a partition.

Single disk RAID 0 arrays from RAID controllers are not equivalent to whole disks. The `hardware_raid_controllers` page explains in detail.

## Bit Torrent

Bit torrent performs 16KB random reads/writes. The 16KB writes cause read-modify-write overhead. The read-modify-write overhead can reduce performance by a factor of 16 with 128KB record sizes when the amount of data written exceeds system memory. This can be avoided by using a dedicated dataset for bit torrent downloads with recordsize=16KB.

When the files are read sequentially through a HTTP server, the random nature in which the files were generated creates fragmentation that has been observed to reduce sequential read performance by a factor of two on 7200RPM hard disks. If performance is a problem, fragmentation can be eliminated by rewriting the files sequentially in either of two ways:

The first method is to configure your client to download the files to a temporary directory and then copy them into their final location when the downloads are finished, provided that your client supports this.

The second method is to use send/recv to recreate a dataset sequentially.

In practice, defragmenting files obtained through bit torrent should only improve performance when the files are stored on magnetic storage and are subject to significant sequential read workloads after creation.

## Database workloads

Setting `redundant_metadata=most` can increase IOPS by at least a few percentage points by eliminating redundant metadata at the lowest level of the indirect block tree. This comes with the caveat that data loss will occur if a metadata block pointing to data blocks is corrupted and there are no duplicate copies, but this is generally not a problem in production on mirrored or raidz vdevs.

### MySQL

#### InnoDB

Make separate datasets for InnoDB's data files and log files. Set `recordsize=16K` on InnoDB's data files to avoid expensive partial record writes and leave recordsize=128K on the log files. Set `primarycache=metadata` on both to prefer InnoDB's caching[^5]. Set `logbias=throughput` on the data to stop ZIL from writing twice.

Set `innodb_doublewrite=0` in my.cnf to prevent innodb from writing twice. The double writes are a data integrity feature meant to protect against corruption from partially-written records, but those are not possible on ZFS. It should be noted that [Percona’s blog had advocated](https://www.percona.com/blog/2014/05/23/improve-innodb-performance-write-bound-loads/) using an ext4 configuration where double writes were turned off for a performance gain, but later recanted it because it caused data corruption. Following a well timed power failure, an in place filesystem such as ext4 can have half of a 8KB record be old while the other half would be new. This would be the corruption that caused Percona to recant its advice. However, ZFS’ copy on write design would cause it to return the old correct data following a power failure (no matter what the timing is). That prevents the corruption that the double write feature is intended to prevent from ever happening. The double write feature is therefore unnecessary on ZFS and can be safely turned off for better performance.

On Linux, the driver's AIO implementation is a compatibility shim that just barely passes the POSIX standard. InnoDB performance suffers when using its default AIO codepath. Set `innodb_use_native_aio=0` and `innodb_use_atomic_writes=0` in my.cnf to disable AIO. Both of these settings must be disabled to disable AIO.

### PostgreSQL

Make separate datasets for PostgreSQL's data and WAL. Set `compression=lz4` and `recordsize=32K` (64K also work well, as does the 128K default) on both. Previous advice before `compression=lz4` was to to set `recordsize=8K` to match PostgreSQL's 8K page size to avoid write amplification, but compression often causes even bigger performance improvements[^6], and compression is only effective when given larger `recordesize`.

Configure `full_page_writes = off` for PostgreSQL, as ZFS will never commit a partial write. But do not do this if you set `recordsize` \< 8K for some reason, or if there is any chance that somebody may copy this database config to a non-ZFS system, as PostgreSQL can end up with corrupt data on power loss if the filesystem does not provide at least Postgres-page-sized atomic writes[^7].

For a database with large updates, experiment with `logbias=throughput` on PostgreSQL's data to avoid writing twice, but be aware that with this setting smaller updates can cause severe fragmentation.

### SQLite

Make a separate dataset for the database. Set the recordsize to 64K. Set the SQLite page size to 65536 bytes[^8].

Note that SQLite databases typically are not exercised enough to merit special tuning, but this will provide it. Note the side effect on cache size mentioned at SQLite.org[^9].

## File servers

Create a dedicated dataset for files being served.

See `Sequential workloads <sequential_workloads>` for configuration recommendations.

### Samba

Windows/DOS clients doesn't support case sensitive file names. If your main workload won't need case sensitivity for other supported clients, create dataset with `zfs create -o casesensitivity=insensitive` so Samba may search filenames faster in future[^10].

See `case sensitive` option in [smb.conf(5)](https://www.samba.org/samba/docs/current/man-html/smb.conf.5.html).

## Sequential workloads

Set `recordsize=1M` on datasets that are subject to sequential workloads. Read `Larger record sizes <larger_record_sizes>` for documentation on things that should be known before setting 1M record sizes.

Set `compression=lz4` as per the general recommendation for `LZ4
compression <lz4_compression>`.

## Video games directories

Create a dedicated dataset, use chown to make it user accessible (or create a directory under it and use chown on that) and then configure the game download application to place games there. Specific information on how to configure various ones is below.

See `Sequential workloads <sequential_workloads>` for configuration recommendations before installing games.

Note that the performance gains from this tuning are likely to be small and limited to load times. However, the combination of 1M records and LZ4 will allow more games to be stored, which is why this tuning is documented despite the performance gains being limited. A steam library of 300 games (mostly from humble bundle) that had these tweaks applied to it saw 20% space savings. Both faster load times and significant space savings are possible on compressible games when this tuning has been done. Games whose assets are already compressed will see little to no benefit.

### Lutris

Open the context menu by left clicking on the triple bar icon in the upper right. Go to "Preferences" and then the "System options" tab. Change the default installation directory and click save.

### Steam

Go to "Settings" -\> "Downloads" -\> "Steam Library Folders" and use "Add Library Folder" to set the directory for steam to use to store games. Make sure to set it to the default by right clicking on it and clicking "Make Default Folder" before closing the dialogue.

If you'll use Proton to run non-native games, create dataset with `zfs create -o casesensitivity=insensitive` so Wine may search filenames faster in future[^11].

## Wine

Windows file systems' standard behavior is to be case-insensitive. Create dataset with `zfs create -o casesensitivity=insensitive` so Wine may search filenames faster in future[^12].

## Virtual machines

Virtual machine images on ZFS should be stored using either zvols or raw files to avoid unnecessary overhead. The recordsize/volblocksize and guest filesystem may be configured to match to avoid overhead from partial record modification, see `zvol volblocksize <zvol_volblocksize>`. If raw files are used, a separate dataset should be used to make it easy to configure recordsize independently of other things stored on ZFS.

### QEMU / KVM / Xen

AIO should be used to maximize IOPS when using files for guest storage.

**Footnotes**

[^1]: \<https://github.com/openzfs/zfs/pull/12406\>

[^2]: \<https://patchwork.kernel.org/project/linux-<security-module/patch/20190626121943.131390-2-glider@google.com>/#22731857\>

[^3]: \<https://patchwork.kernel.org/project/linux-<security-module/patch/20190626121943.131390-2-glider@google.com>/#22731857\>

[^4]: \<http://www.anandtech.com/show/6489/playing-with-op\>

[^5]: \<https://www.patpro.net/blog/index.php/2014/03/09/2617-mysql-on-zfs-on-freebsd/\>

[^6]: \<https://github.com/openzfs/openzfs-docs/pull/369\>

[^7]: <https://wiki.postgresql.org/wiki/Full_page_writes>

[^8]: \<https://www.sqlite.org/pragma.html#pragma_page_size\>

[^9]: \<https://www.sqlite.org/pgszchng2016.html\>

[^10]: \<https://github.com/openzfs/zfs/pull/13790\>

[^11]: \<https://github.com/openzfs/zfs/pull/13790\>

[^12]: \<https://github.com/openzfs/zfs/pull/13790\>

---

<!-- source: openzfs-docs/Performance and Tuning/ZFS Transaction Delay.rst -->

# OpenZFS Transaction Delay

OpenZFS write operations are delayed when the backend storage isn't able to accommodate the rate of incoming writes. This delay process is known as the OpenZFS write throttle. As different hardware and workloads have different performance characteristics, tuning the write throttle is hardware and workload specific.

Writes are grouped into transactions. Transactions are grouped into transaction groups. When a transaction group is synced to disk, all transactions in that group are considered complete. When a delay is applied to a transaction it delays the transaction's assignment into a transaction group.

To check if write throttle is activated on a pool, monitor the dmu_tx_delay and/or dmu_tx_dirty_delay kstat counters.

If there is already a write transaction waiting, the delay is relative to when that transaction will finish waiting. Thus the calculated delay time is independent of the number of threads concurrently executing transactions.

If there is only one waiter, the delay is relative to when the transaction started, rather than the current time. This credits the transaction for "time already served." For example, if a write transaction requires reading indirect blocks first, then the delay is counted at the start of the transaction, just prior to the indirect block reads.

The minimum time for a transaction to take is calculated as:

    min_time = zfs_delay_scale * (dirty - min) / (max - dirty)
    min_time is then capped at 100 milliseconds

The delay has two degrees of freedom that can be adjusted via tunables:

1.  The percentage of dirty data at which we start to delay is defined by zfs_delay_min_dirty_percent. This is typically be at or above zfs_vdev_async_write_active_max_dirty_percent so delays occur after writing at full speed has failed to keep up with the incoming write rate.
2.  The scale of the curve is defined by zfs_delay_scale. Roughly speaking, this variable determines the amount of delay at the midpoint of the curve.

<!-- -->

    delay
     10ms +-------------------------------------------------------------*+
          |                                                             *|
      9ms +                                                             *+
          |                                                             *|
      8ms +                                                             *+
          |                                                            * |
      7ms +                                                            * +
          |                                                            * |
      6ms +                                                            * +
          |                                                            * |
      5ms +                                                           *  +
          |                                                           *  |
      4ms +                                                           *  +
          |                                                           *  |
      3ms +                                                          *   +
          |                                                          *   |
      2ms +                                              (midpoint) *    +
          |                                                  |    **     |
      1ms +                                                  v ***       +
          |             zfs_delay_scale ---------->     ********         |
        0 +-------------------------------------*********----------------+
          0%                    <- zfs_dirty_data_max ->               100%

Note that since the delay is added to the outstanding time remaining on the most recent transaction, the delay is effectively the inverse of IOPS. Here the midpoint of 500 microseconds translates to 2000 IOPS. The shape of the curve was chosen such that small changes in the amount of accumulated dirty data in the first 3/4 of the curve yield relatively small differences in the amount of delay.

The effects can be easier to understand when the amount of delay is represented on a log scale:

    delay
    100ms +-------------------------------------------------------------++
          +                                                              +
          |                                                              |
          +                                                             *+
     10ms +                                                             *+
          +                                                           ** +
          |                                              (midpoint)  **  |
          +                                                  |     **    +
      1ms +                                                  v ****      +
          +             zfs_delay_scale ---------->        *****         +
          |                                             ****             |
          +                                          ****                +
    100us +                                        **                    +
          +                                       *                      +
          |                                      *                       |
          +                                     *                        +
     10us +                                     *                        +
          +                                                              +
          |                                                              |
          +                                                              +
          +--------------------------------------------------------------+
          0%                    <- zfs_dirty_data_max ->               100%

Note here that only as the amount of dirty data approaches its limit does the delay start to increase rapidly. The goal of a properly tuned system should be to keep the amount of dirty data out of that range by first ensuring that the appropriate limits are set for the I/O scheduler to reach optimal throughput on the backend storage, and then by changing the value of zfs_delay_scale to increase the steepness of the curve.

Code reference: [dmu_tx.c](https://github.com/openzfs/zfs/blob/master/module/zfs/dmu_tx.c#L866)

---

<!-- source: openzfs-docs/Performance and Tuning/ZIO Scheduler.rst -->

# ZFS I/O (ZIO) Scheduler

ZFS issues I/O operations to leaf `vdevs </Basic Concepts/Pool Structure/VDEVs>` (usually devices) to satisfy and complete I/Os. The ZIO scheduler determines when and in what order those operations are issued. Operations are divided into nine I/O classes prioritized in the following order:

| Priority | I/O Class | Description | I/O Type |
|----|----|----|----|
| highest | sync read | most reads | interactive |
|  | sync write | as defined by application or via 'zfs' 'sync' property | interactive |
|  | async read | prefetch reads | interactive |
| see below | async write | most writes | interactive |
|  | scrub read | scan reads: includes both scrub and resilver | non-interactive |
|  | removal | vdev removal reflow | non-interactive |
|  | initializing | vdev space initialization | non-interactive |
|  | trim | TRIM/UNMAP requests | interactive |
| lowest | rebuild | sequential reconstruction | non-interactive |

For interactive I/Os each queue defines the minimum and maximum number of concurrent operations issued to the device. Each device also respects an aggregate maximum - [zfs_vdev_max_active](../Performance and Tuning/Module Parameters.html#zfs-vdev-max-active). Note that the sum of the per-queue minimums must not exceed the aggregate maximum. If the sum of the per-queue maximums exceeds the aggregate maximum, then the number of active I/Os may reach [zfs_vdev_max_active](../Performance and Tuning/Module Parameters.html#zfs-vdev-max-active), in which case no further I/Os are issued regardless of whether all per-queue minimums have been met.

For non-interactive I/O (scrub, resilver, removal, initializing, and rebuild), the number of concurrently-active I/Os is limited to <span id="min_active">min_active</span>, unless the vdev is "idle". When there are no interactive I/Os active (sync or async), and [zfs_vdev_nia_delay](../Performance and Tuning/Module Parameters.html#zfs-vdev-nia-delay) I/Os have completed since the last interactive I/O, then the vdev is considered to be "idle", and the number of concurrently-active non-interactive I/Os is increased to <span id="max_active">max_active</span>.

| I/O Class | Min Active Parameter | Max Active Parameter |
|----|----|----|
| sync read | `zfs_vdev_sync_read_min_active` | `zfs_vdev_sync_read_max_active` |
| sync write | `zfs_vdev_sync_write_min_active` | `zfs_vdev_sync_write_max_active` |
| async read | `zfs_vdev_async_read_min_active` | `zfs_vdev_async_read_max_active` |
| async write | `zfs_vdev_async_write_min_active` | `zfs_vdev_async_write_max_active` |
| scrub read | `zfs_vdev_scrub_min_active` | `zfs_vdev_scrub_max_active` |
| removal | `zfs_vdev_removal_min_active` | `zfs_vdev_removal_max_active` |
| initializing | `zfs_vdev_initializing_min_active` | `zfs_vdev_initializing_max_active` |
| trim | `zfs_vdev_trim_min_active` | `zfs_vdev_trim_max_active` |
| rebuild | `zfs_vdev_rebuild_min_active` | `zfs_vdev_rebuild_max_active` |

I/O queue statistics include most of the I/Os classes and can be viewed via the [zpool iostat -q](https://openzfs.github.io/openzfs-docs/man/master/8/zpool-iostat.8.html#q) command

For many physical devices, throughput increases with the number of concurrent operations, but latency typically suffers. Further, physical devices typically have a limit at which more concurrent operations have no effect on throughput or can cause the disk performance to decrease.

The ZIO scheduler selects the next operation to issue by first looking for an I/O class whose minimum has not been satisfied. Once all are satisfied and the aggregate maximum has not been hit, the scheduler looks for classes whose maximum has not been satisfied. Iteration through the I/O classes is done in the order specified above. No further operations are issued if the aggregate maximum number of concurrent operations has been hit or if there are no operations queued for an I/O class that has not hit its maximum. Every time an I/O is queued or an operation completes, the I/O scheduler looks for new operations to issue.

In general, smaller max_active's will lead to lower latency of synchronous operations. Larger max_active's may lead to higher overall throughput, depending on underlying storage and the I/O mix.

The ratio of the queues' max_actives determines the balance of performance between reads, writes, and scrubs. For example, when there is contention, increasing zfs_vdev_scrub_max_active will cause the scrub or resilver to complete more quickly, but reads and writes to have higher latency and lower throughput.

All I/O classes have a fixed maximum number of outstanding operations except for the async write class. Asynchronous writes represent the data that is committed to stable storage during the syncing stage for transaction groups. Transaction groups enter the syncing state periodically so the number of queued async writes quickly bursts up and then reduce down to zero. The zfs_txg_timeout tunable (default=5 seconds) sets the target interval for txg sync. Thus a burst of async writes every 5 seconds is a normal ZFS I/O pattern.

Rather than servicing I/Os as quickly as possible, the ZIO scheduler changes the maximum number of active async write I/Os according to the amount of dirty data in the pool. Since both throughput and latency typically increase as the number of concurrent operations issued to physical devices, reducing the burstiness in the number of concurrent operations also stabilizes the response time of operations from other queues. This is particularly important for the sync read and write queues, where the periodic async write bursts of the txg sync can lead to device-level contention. In broad strokes, the ZIO scheduler issues more concurrent operations from the async write queue as there's more dirty data in the pool.

# Async Write I/O Scheduling

The number of concurrent operations issued for the async write I/O class follows a piece-wise linear function defined by a few adjustable points:

    |                   o---------| <-- zfs_vdev_async_write_max_active
    ^    |                  /^         |
    |    |                 / |         |
    active |                /  |         |
    I/O   |               /   |         |
    count  |              /    |         |
    |             /     |         |
    |------------o      |         | <-- zfs_vdev_async_write_min_active
    0|____________^______|_________|
    0%           |      |        100% of zfs_dirty_data_max
                 |      |
                 |      `-- zfs_vdev_async_write_active_max_dirty_percent
                 `--------- zfs_vdev_async_write_active_min_dirty_percent

Until the amount of dirty data exceeds a minimum percentage of the dirty data allowed in the pool, the I/O scheduler will limit the number of concurrent operations to the minimum. As that threshold is crossed, the number of concurrent operations issued increases linearly to the maximum at the specified maximum percentage of the dirty data allowed in the pool.

Ideally, the amount of dirty data on a busy pool will stay in the sloped part of the function between zfs_vdev_async_write_active_min_dirty_percent and zfs_vdev_async_write_active_max_dirty_percent. If it exceeds the maximum percentage, this indicates that the rate of incoming data is greater than the rate that the backend storage can handle. In this case, we must further throttle incoming writes. See `ZFS Transaction Delay </Performance and Tuning/ZFS Transaction Delay>` for details.

Code reference: [vdev_queue.c](https://github.com/openzfs/zfs/blob/master/module/zfs/vdev_queue.c#L42)

---

<!-- source: openzfs-docs/Performance and Tuning/_module_parameters_intro.rst -->

Most OpenZFS kernel module parameters are accessible in the SysFS `/sys/module/zfs/parameters` directory. Current values can be observed by

```
cat /sys/module/zfs/parameters/PARAMETER
```

Many of these can be changed by writing new values. These are denoted by `Change: Dynamic` in the parameter details below.

```
echo NEWVALUE >> /sys/module/zfs/parameters/PARAMETER
```

If the parameter is not dynamically adjustable, an error can occur and the value will not be set. It can be helpful to check the permissions for the PARAMETER file in SysFS.

In some cases, the parameter must be set prior to loading the kernel modules or it is desired to have the parameters set automatically at boot time. For many distros, this can be accomplished by creating a file named `/etc/modprobe.d/zfs.conf` containing a text line for each module parameter using the format:

    # change PARAMETER for workload XZY to solve problem PROBLEM_DESCRIPTION
    # changed by YOUR_NAME on DATE
    options zfs PARAMETER=VALUE

Some parameters related to ZFS operations are located in module parameters other than in the `zfs` kernel module. For example, the `icp` kernel module parameters are visible in the `/sys/module/icp/parameters` directory and can be set by default at boot time by changing the `/etc/modprobe.d/icp.conf` file.

See the man page for *modprobe.d* for more information.

On FreeBSD the same tunables are exposed as sysctls under the `vfs.zfs` tree, for example `sysctl vfs.zfs.arc.max`, and can be set at boot time from `/boot/loader.conf`.

To observe the list of parameters supported by the modules you actually have installed, along with a short synopsis of each, use the `modinfo` command:

```
modinfo zfs
```

# Manual pages

The [zfs(4)](../man/master/4/zfs.4.html) and [spl(4)](../man/master/4/spl.4.html) man pages (previously `zfs-` and `spl-module-parameters(5)`, respectively, prior to OpenZFS 2.1) are the authoritative description of the module parameters and are shipped with the version of OpenZFS you run.

This page is generated from the same sources for every supported release, and adds the information that the man pages do not carry: which versions a parameter exists in, how its default changed between them, and the accumulated advice of ZFS developers and practitioners about when to change it.

Use the selector above to restrict the page to the parameters that exist in a particular OpenZFS release, and the box next to it to narrow the list down by name. Leave the selector at *All versions* to search the full history, including parameters that have since been removed.

---

<!-- source: openzfs-docs/Performance and Tuning/index.rst -->

# Performance and Tuning

<div class="toctree" data-maxdepth="2" data-caption="Contents:" data-glob="">

- 

</div>

---

<!-- source: freebsd-handbook/zfs/_index.adoc -->

# The Z File System (ZFS)

ifdef::env-beastie[]
ifdef::backend-html5[]
endif::[]
ifndef::book[]
include::shared/authors.adoc[]
include::shared/mirrors.adoc[]
include::shared/releases.adoc[]
include::shared/attributes/attributes-{{% lang %}}.adoc[]
include::shared/{{% lang %}}/teams.adoc[]
include::shared/{{% lang %}}/mailing-lists.adoc[]
include::shared/{{% lang %}}/urls.adoc[]
toc::[]
endif::[]
ifdef::backend-pdf,backend-epub3[]
include::../../../../../shared/asciidoctor.adoc[]
endif::[]
endif::[]

ifndef::env-beastie[]
toc::[]
include::../../../../../shared/asciidoctor.adoc[]
endif::[]

ZFS is an advanced file system designed to solve major problems found in previous storage subsystem software.

Originally developed at Sun Microsystems(TM), ongoing open source ZFS development has moved to the https://openzfs.org[OpenZFS Project].

ZFS has three major design goals:

* Data integrity: All data includes a crossref:zfs[zfs-term-checksum,checksum] of the data. ZFS calculates checksums and writes them along with the data. When reading that data later, ZFS recalculates the checksums. If the checksums do not match, meaning detecting one or more data errors, ZFS will attempt to automatically correct errors when ditto-, mirror-, or parity-blocks are available.
* Pooled storage: adding physical storage devices to a pool, and allocating storage space from that shared pool. Space is available to all file systems and volumes, and increases by adding new storage devices to the pool.
* Performance: caching mechanisms provide increased performance.
crossref:zfs[zfs-term-arc,ARC] is an advanced memory-based read cache.
ZFS provides a second level disk-based read cache with crossref:zfs[zfs-term-l2arc,L2ARC], and a disk-based synchronous write cache named crossref:zfs[zfs-term-zil,ZIL].

A complete list of features and terminology is in crossref:zfs[zfs-term, ZFS Features and Terminology].

## What Makes ZFS Different

More than a file system, ZFS is fundamentally different from traditional file systems.
Combining the traditionally separate roles of volume manager and file system provides ZFS with unique advantages.
The file system is now aware of the underlying structure of the disks.
Traditional file systems could exist on a single disk at a time.
If there were two disks then creating two separate file systems was necessary.
A traditional hardware RAID configuration avoided this problem by presenting the operating system with a single logical disk made up of the space provided by physical disks on top of which the operating system placed a file system.
Even with software RAID solutions like those provided by GEOM, the UFS file system living on top of the RAID believes it is dealing with a single device.
ZFS' combination of the volume manager and the file system solves this and allows the creation of file systems that all share a pool of available storage.
One big advantage of ZFS' awareness of the physical disk layout is that existing file systems grow automatically when adding extra disks to the pool.
This new space then becomes available to the file systems.
ZFS can also apply different properties to each file system.
This makes it useful to create separate file systems and datasets instead of a single monolithic file system.

## Quick Start Guide

The FreeBSD installer can install the system directly onto a ZFS pool, a configuration known as Root-on-ZFS; see crossref:bsdinstall[bsdinstall-part-zfs,Guided Root-on-ZFS].
This section shows how to create and manage additional ZFS pools and datasets on a running system.

FreeBSD can mount ZFS pools and datasets during system initialization.
To enable it, run:

```
# sysrc zfs_enable="YES"
```

This adds `zfs_enable="YES"` to [.filename]#/etc/rc.conf#.
Running `service zfs enable` makes the same change.

Then start the service:

```
# service zfs start
```

The examples in this section assume three SATA disks with the device names [.filename]#ada0#, [.filename]#ada1#, and [.filename]#ada2#.
Users of SCSI/SAS hardware should instead use [.filename]#da# device names, and users of NVMe storage [.filename]#nda# device names.

### Single Disk Pool

Create a GPT partition on an empty disk first.
Then add a partition of type `freebsd-zfs` from which a single, non-redundant pool is created:

```
# gpart create -s gpt ada1
# gpart add -t freebsd-zfs ada1
# zpool create example /dev/ada1p1
```

To view the new pool, review the output of `df`:

```
# df /example
Filesystem     1K-blocks    Used    Avail Capacity  Mounted on
example         17547136       0 17547136     0%    /example
```

This output shows creating and mounting of the `example` pool, and that it is now accessible as a file system.
Create files for users to browse:

```
# cd /example
# ls
# touch testfile
# ls -al
total 4
drwxr-xr-x   2 root  wheel    3 Aug 29 23:15 .
drwxr-xr-x  21 root  wheel  512 Aug 29 23:12 ..
-rw-r--r--   1 root  wheel    0 Aug 29 23:15 testfile
```

This pool is not using any advanced ZFS features and properties yet.
To create a dataset on this pool with compression enabled:

```
# zfs create example/compressed
# zfs set compression=gzip example/compressed
```

The `example/compressed` dataset is now a ZFS compressed file system.
Try copying some large files to [.filename]#/example/compressed#.

Disable compression with:

```
# zfs set compression=off example/compressed
```

To unmount a file system, use `zfs umount` and then verify with `df`:

```
# zfs umount example/compressed
# df
Filesystem   1K-blocks    Used    Avail Capacity  Mounted on
example       17547008       0 17547008     0%    /example
```

To re-mount the file system to make it accessible again, use `zfs mount` and verify with `df`:

```
# zfs mount example/compressed
# df
Filesystem         1K-blocks    Used    Avail Capacity  Mounted on
example             17547008       0 17547008     0%    /example
example/compressed  17547008       0 17547008     0%    /example/compressed
```

Running `mount` shows the pool and file systems:

```
# mount
/dev/ada0p1 on / (ufs, local)
devfs on /dev (devfs, local)
/dev/ada0p2 on /usr (ufs, local, soft-updates)
example on /example (zfs, local)
example/compressed on /example/compressed (zfs, local)
```

Use ZFS datasets like any file system after creation.
Set other available features on a per-dataset basis when needed.
The example below creates a new file system called `data`.
It assumes the file system contains important files and configures it to store two copies of each data block.

```
# zfs create example/data
# zfs set copies=2 example/data
```

Use `df` to see the data and space usage:

```
# df
Filesystem        1K-blocks    Used    Avail Capacity  Mounted on
/dev/ada0p1         2026030  235234  1628714    13%    /
devfs                     1       1        0   100%    /dev
/dev/ada0p2        54098308 1032864 48737580     2%    /usr
example            17547008       0 17547008     0%    /example
example/compressed 17547008       0 17547008     0%    /example/compressed
example/data       17547008       0 17547008     0%    /example/data
```

Notice that all file systems in the pool have the same available space.
Using `df` in these examples shows that the file systems use the space they need and all draw from the same pool.
ZFS gets rid of concepts such as volumes and partitions, and allows several file systems to share the same pool.

To destroy the file systems and then the pool that is no longer needed:

```
# zfs destroy example/compressed
# zfs destroy example/data
# zpool destroy example
```

### RAID-Z

Disks fail.
One way to avoid data loss from disk failure is to use RAID.
ZFS supports this feature in its pool design.
RAID-Z pools require three or more disks but provide more usable space than mirrored pools.

This example creates a RAID-Z pool.
First the GPT partitions are created on each disk, then specify these GPT partitions to add to the pool using the `raidz` keyword:

```
# gpart create -s gpt ada0
# gpart add -t freebsd-zfs ada0
# gpart create -s gpt ada1
# gpart add -t freebsd-zfs ada1
# gpart create -s gpt ada2
# gpart add -t freebsd-zfs ada2
# zpool create storage raidz ada0p1 ada1p1 ada2p1
```

[NOTE]
====
Keeping the number of devices used in a RAID-Z configuration between three and nine is recommended.
For environments requiring a single pool consisting of 10 disks or more, consider breaking it up into smaller RAID-Z groups.
If two disks are available, ZFS mirroring provides redundancy if required.
Refer to man:zpool[8] for more details.
====

The previous example created the `storage` zpool.
This example makes a new file system called `home` in that pool:

```
# zfs create storage/home
```

Enable compression and store an extra copy of directories and files:

```
# zfs set copies=2 storage/home
# zfs set compression=gzip storage/home
```

To make this the new home directory for users, copy the user data to this directory and create the appropriate symbolic links:

```
# cp -rp /home/* /storage/home
# rm -rf /home /usr/home
# ln -s /storage/home /home
# ln -s /storage/home /usr/home
```

User data is now stored on the freshly-created [.filename]#/storage/home#.
Test by adding a new user and logging in as that user.

Create a file system snapshot to roll back to later:

```
# zfs snapshot storage/home@2026-07-11
```

ZFS creates snapshots of a dataset, not a single directory or file.

The `@` character is a delimiter between the file system or volume name and the snapshot name.
Before deleting an important directory, back up the file system, then roll back to an earlier snapshot in which the directory still exists:

```
# zfs rollback storage/home@2026-07-11
```

To list all available snapshots, run `ls` in the file system's [.filename]#.zfs/snapshot# directory.
For example, to see the snapshot taken:

```
# ls /storage/home/.zfs/snapshot
```

Write a script to take regular snapshots of user data.
Over time, snapshots can use up a lot of disk space.
Remove the previous snapshot using the command:

```
# zfs destroy storage/home@2026-07-11
```

After testing, make [.filename]#/storage/home# the real
[.filename]#/home# with this command:

```
# zfs set mountpoint=/home storage/home
```

Run `df` and `mount` to confirm that the system now treats the file system as the real [.filename]#/home#:

```
# mount
/dev/ada0p1 on / (ufs, local)
devfs on /dev (devfs, local)
/dev/ada0p2 on /usr (ufs, local, soft-updates)
storage on /storage (zfs, local)
storage/home on /home (zfs, local)
# df
Filesystem   1K-blocks    Used    Avail Capacity  Mounted on
/dev/ada0p1    2026030  235240  1628708    13%    /
devfs                1       1        0   100%    /dev
/dev/ada0p2   54098308 1032826 48737618     2%    /usr
storage       26320512       0 26320512     0%    /storage
storage/home  26320512       0 26320512     0%    /home
```

This completes the RAID-Z configuration.
Add daily status updates about the created file systems to the nightly man:periodic[8] runs by adding this line to [.filename]#/etc/periodic.conf#:

[.programlisting]
```
daily_status_zfs_enable="YES"
```

man:periodic[8] can also run scheduled scrubs of the pool; see crossref:zfs[zfs-zpool-scrub,Scrubbing a Pool].

### Recovering RAID-Z

Every software RAID has a method of monitoring its `state`.
View the status of RAID-Z devices using:

```
# zpool status -x
```

If all pools are crossref:zfs[zfs-term-online,Online] and everything is normal, the message shows:

```
all pools are healthy
```

If there is a problem, perhaps a disk being in the
crossref:zfs[zfs-term-offline,Offline] state, the pool state will look like this:

```
  pool: storage
 state: DEGRADED
status: One or more devices has been taken offline by the administrator.
        Sufficient replicas exist for the pool to continue functioning in a
        degraded state.
action: Online the device using 'zpool online' or replace the device with
        'zpool replace'.
  scan: none requested
config:

        NAME        STATE     READ WRITE CKSUM
        storage     DEGRADED     0     0     0
          raidz1-0  DEGRADED     0     0     0
            ada0p1  ONLINE       0     0     0
            ada1p1  OFFLINE      0     0     0
            ada2p1  ONLINE       0     0     0

errors: No known data errors
```

"OFFLINE" shows the administrator took [.filename]#ada1p1# offline using:

```
# zpool offline storage ada1p1
```

Power down the computer now and replace [.filename]#ada1p1#.
Recreate the GPT partition of type `freebsd-zfs` on the new disk.
Power up the computer and return [.filename]#ada1p1# to the pool:

```
# zpool replace storage ada1p1
```

Next, check the status again, this time without `-x` to display all pools:

```
# zpool status storage
  pool: storage
 state: ONLINE
  scan: resilvered 3.21G in 00:04:36 with 0 errors on Sat Jul 11 10:32:19 2026
config:

        NAME        STATE     READ WRITE CKSUM
        storage     ONLINE       0     0     0
          raidz1-0  ONLINE       0     0     0
            ada0p1  ONLINE       0     0     0
            ada1p1  ONLINE       0     0     0
            ada2p1  ONLINE       0     0     0

errors: No known data errors
```

In this example, everything is normal.

### Data Verification

ZFS uses checksums to verify the integrity of stored data.
Creating file systems automatically enables them.

[WARNING]
====
Disabling Checksums is possible but _not_ recommended!
Checksums take little storage space and provide data integrity.
Most ZFS features will not work properly with checksums disabled.
Disabling these checksums will not increase performance noticeably.
====

Verifying the data checksums (called _scrubbing_) ensures integrity of the `storage` pool with:

```
# zpool scrub storage
```

The duration of a scrub depends on the amount of data stored.
Larger amounts of data will take proportionally longer to verify.
Since scrubbing is I/O intensive, ZFS allows a single scrub to run on each pool at a time.
After scrubbing completes, view the status with `zpool status`:

```
# zpool status storage
  pool: storage
 state: ONLINE
  scan: scrub repaired 0B in 00:19:16 with 0 errors on Sat Jul 11 10:32:19 2026
config:

        NAME        STATE     READ WRITE CKSUM
        storage     ONLINE       0     0     0
          raidz1-0  ONLINE       0     0     0
            ada0p1  ONLINE       0     0     0
            ada1p1  ONLINE       0     0     0
            ada2p1  ONLINE       0     0     0

errors: No known data errors
```

Displaying the completion date of the last scrubbing helps decide when to start another.
Routine scrubs help protect data from silent corruption and ensure the integrity of the pool.

Refer to man:zfs[8] and man:zpool[8] for other ZFS options.

## `zpool` Administration

ZFS administration uses two main utilities.
The `zpool` utility controls the operation of the pool and allows adding, removing, replacing, and managing disks.
The crossref:zfs[zfs-zfs,`zfs`] utility allows creating, destroying, and
managing datasets, both crossref:zfs[zfs-term-filesystem,file systems] and
crossref:zfs[zfs-term-volume,volumes].

### Creating and Destroying Storage Pools

The most important decision when creating a ZFS storage pool is which types of vdevs to group the physical disks into.
See the list of crossref:zfs[zfs-term-vdev,vdev types] for details about the possible options.
The vdev types determine the redundancy, capacity, and performance characteristics of a pool.
A pool's layout is not fixed forever at creation time.
Mirrors allow adding new disks to the vdev, and stripes upgrade to mirrors by attaching a new disk to the vdev.
RAID-Z vdevs grow one disk at a time with crossref:zfs[zfs-zpool-raidz-expansion,RAID-Z expansion], which requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
Adding new vdevs expands a pool at any time, and crossref:zfs[zfs-zpool-attach,removing top-level vdevs] is possible within limits.
Reshaping a live pool takes time and I/O bandwidth, so choosing suitable vdev types up front remains important.

Create a simple mirror pool on disks containing GPT partitions of type `freebsd-zfs`:

```
# zpool create mypool mirror /dev/ada1p1 /dev/ada2p1
# zpool status
  pool: mypool
 state: ONLINE
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada1p1  ONLINE       0     0     0
            ada2p1  ONLINE       0     0     0

errors: No known data errors
```

To create more than one vdev with a single command, specify groups of disks separated by the vdev type keyword, `mirror` in this example:

```
# zpool create mypool mirror /dev/ada1p1 /dev/ada2p1 mirror /dev/ada3p1 /dev/ada4p1
# zpool status
  pool: mypool
 state: ONLINE
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada1p1  ONLINE       0     0     0
            ada2p1  ONLINE       0     0     0
          mirror-1  ONLINE       0     0     0
            ada3p1  ONLINE       0     0     0
            ada4p1  ONLINE       0     0     0

errors: No known data errors
```

Pools can also use partitions rather than whole disks.
Putting ZFS in a separate partition allows the same disk to have other partitions for other purposes.
In particular, it allows adding partitions with bootcode and file systems needed for booting.
This allows booting from disks that are also members of a pool.
ZFS adds no performance penalty on FreeBSD when using a partition rather than a whole disk.
Using partitions also allows the administrator to _under-provision_ the disks, using less than the full capacity.
If a future replacement disk of the same nominal size as the original actually has a slightly smaller capacity, the smaller partition will still fit, using the replacement disk.

Create a crossref:zfs[zfs-term-vdev-raidz,RAID-Z2] pool using partitions:

```
# zpool create mypool raidz2 /dev/ada0p1 /dev/ada1p1 /dev/ada2p1 /dev/ada3p1 /dev/ada4p1 /dev/ada5p1
# zpool status
  pool: mypool
 state: ONLINE
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          raidz2-0  ONLINE       0     0     0
            ada0p1  ONLINE       0     0     0
            ada1p1  ONLINE       0     0     0
            ada2p1  ONLINE       0     0     0
            ada3p1  ONLINE       0     0     0
            ada4p1  ONLINE       0     0     0
            ada5p1  ONLINE       0     0     0

errors: No known data errors
```

ZFS aligns and sizes its smallest writes to each vdev based on the vdev's `ashift` value, the base 2 logarithm of the sector size.
OpenZFS detects the sector size the disks report when creating a vdev and chooses `ashift` accordingly.
Some drives report 512-byte sectors for compatibility while using 4096-byte sectors internally.
Create pools on such drives with an explicit `-o ashift=12` to force 4096-byte alignment:

```
# zpool create -o ashift=12 mypool mirror /dev/ada1p1 /dev/ada2p1
```

Setting the man:sysctl[8] variable `vfs.zfs.vdev.min_auto_ashift` to `12` gives the same result for pool creation and for later `zpool add` and `zpool attach` operations.
`ashift` is a property of each vdev, not of the pool as a whole.
It is fixed when creating the vdev and cannot change afterwards, so verify it before committing data to a pool.

Destroy a pool that is no longer needed to reuse the disks.
Destroying a pool requires unmounting the file systems in that pool first.
If any dataset is in use, the unmount operation fails without destroying the pool.
Force the pool destruction with `-f`.
This can cause undefined behavior in applications which had open files on those datasets.

### Pool Properties

Like datasets, pools have properties that report status and control behavior.
Display every property of a pool with `zpool get all _mypool_`, or name specific properties:

```
# zpool get health,capacity mypool
NAME    PROPERTY  VALUE   SOURCE
mypool  health    ONLINE  -
mypool  capacity  27%     -
```

Change a writable property with `zpool set`:

```
# zpool set comment="Backup pool" mypool
# zpool get comment mypool
NAME    PROPERTY  VALUE        SOURCE
mypool  comment   Backup pool  local
```

Properties like `size`, `capacity`, `fragmentation`, and `health` are read-only status values.
Others change how the pool behaves; this chapter uses `autoexpand` to grow a pool automatically (crossref:zfs[zfs-zpool-online,Growing a Pool]), `autoreplace` with hot spares (crossref:zfs[zfs-zpool-spares,Hot Spares and Automatic Replacement with zfsd]), `autotrim` on SSD pools (crossref:zfs[zfs-zpool-trim,TRIM and Initialization]), and `compatibility` for portable pools (crossref:zfs[zfs-zpool-upgrade,Upgrading a Storage Pool]).
Set properties at pool creation time by passing `-o` to `zpool create`, as shown with `ashift` above.
man:zpoolprops[7] describes every pool property.

### Adding and Removing Devices

Two ways exist for adding disks to a pool: attaching a disk to an existing vdev with `zpool attach`, or adding vdevs to the pool with `zpool add`.
Some crossref:zfs[zfs-term-vdev,vdev types] allow adding disks to the vdev after creation.
RAID-Z vdevs accept new disks only through crossref:zfs[zfs-zpool-raidz-expansion,RAID-Z expansion].

A pool created with a single disk lacks redundancy.
It can detect corruption but can not repair it, because there is no other copy of the data.
The crossref:zfs[zfs-term-copies,copies] property may be able to recover from a small failure such as a bad sector,
but does not provide the same level of protection as mirroring or RAID-Z.
Starting with a pool consisting of a single disk vdev, use `zpool attach` to add a new disk to the vdev, creating a mirror.
Also use `zpool attach` to add new disks to a mirror group, increasing redundancy and read performance.
When partitioning the disks used for the pool, replicate the layout of the first disk on to the second.
Use `gpart backup` and `gpart restore` to make this process easier.

Upgrade the single disk (stripe) vdev [.filename]#ada0p3# to a mirror by attaching [.filename]#ada1p3#:

```
# zpool status
  pool: mypool
 state: ONLINE
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          ada0p3    ONLINE       0     0     0

errors: No known data errors
# zpool attach mypool ada0p3 ada1p3
Make sure to wait until resilver is done before rebooting.
# gpart bootcode -b /boot/pmbr -p /boot/gptzfsboot -i 1 ada1
partcode written to ada1p1
bootcode written to ada1
# zpool status
  pool: mypool
 state: ONLINE
status: One or more devices is currently being resilvered.  The pool will
        continue to function, possibly in a degraded state.
action: Wait for the resilver to complete.
  scan: resilver in progress since Sat Jul 11 11:15:25 2026
        738M scanned at 105M/s, 522M issued at 74.6M/s, 781M total
        522M resilvered, 66.84% done, 00:00:03 to go
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0  (resilvering)

errors: No known data errors
# zpool status
  pool: mypool
 state: ONLINE
  scan: resilvered 781M in 00:00:16 with 0 errors on Sat Jul 11 11:18:36 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0

errors: No known data errors
```

When adding disks to the existing vdev is not an option, an alternative method is to add another vdev to the pool.
Adding vdevs provides higher performance by distributing writes across the vdevs.
Each vdev provides its own redundancy.
Mixing vdev types like `mirror` and `RAID-Z` is possible but discouraged.
Adding a non-redundant vdev to a pool containing mirror or RAID-Z vdevs risks the data on the entire pool.
Distributing writes means a failure of the non-redundant disk will result in the loss of a fraction of every block written to the pool.

ZFS stripes data across each of the vdevs.
For example, with two mirror vdevs, this is effectively a RAID 10 that stripes writes across two sets of mirrors.
ZFS allocates space so that each vdev reaches 100% full at the same time.
Having vdevs with different amounts of free space will lower performance, as more data writes go to the less full vdev.

When attaching new devices to a boot pool, remember to update the bootcode.

Attach a second mirror group ([.filename]#ada2p3# and [.filename]#ada3p3#) to the existing mirror:

```
# zpool status
  pool: mypool
 state: ONLINE
  scan: resilvered 781M in 00:00:16 with 0 errors on Sat Jul 11 12:11:56 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0

errors: No known data errors
# zpool add mypool mirror ada2p3 ada3p3
# gpart bootcode -b /boot/pmbr -p /boot/gptzfsboot -i 1 ada2
partcode written to ada2p1
bootcode written to ada2
# gpart bootcode -b /boot/pmbr -p /boot/gptzfsboot -i 1 ada3
partcode written to ada3p1
bootcode written to ada3
# zpool status
  pool: mypool
 state: ONLINE
  scan: resilvered 781M in 00:00:16 with 0 errors on Sat Jul 11 09:58:28 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
          mirror-1  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0
            ada3p3  ONLINE       0     0     0

errors: No known data errors
```

`zpool add` also attaches dedicated log and cache devices to an existing pool.
A crossref:zfs[zfs-term-vdev-log,log] vdev stores the ZFS intent log on separate low-latency storage, accelerating synchronous writes such as those issued by databases and NFS.
Mirror log devices, because losing an unmirrored log device together with a system crash costs the pool the last few seconds of synchronous writes; see crossref:zfs[zfs-advanced-zil-slog,"Synchronous Writes, the ZIL, and SLOG"] for sizing and tuning guidance.
A crossref:zfs[zfs-term-vdev-cache,cache] vdev extends the crossref:zfs[zfs-term-arc,ARC] with a second level of read cache on fast storage.
Cache devices need no redundancy, as ZFS reads any block that fails to read from the cache from the original pool disks instead.
The contents of the cache, the crossref:zfs[zfs-term-l2arc,L2ARC], survive reboots by default.

Add a mirrored log vdev and an NVMe cache device to an existing pool:

```
# zpool add mypool log mirror ada4p2 ada5p2
# zpool add mypool cache nda0p2
# zpool status mypool
  pool: mypool
 state: ONLINE
  scan: resilvered 781M in 00:00:16 with 0 errors on Sat Jul 11 09:58:28 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
          mirror-1  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0
            ada3p3  ONLINE       0     0     0
        logs
          mirror-2  ONLINE       0     0     0
            ada4p2  ONLINE       0     0     0
            ada5p2  ONLINE       0     0     0
        cache
          nda0p2    ONLINE       0     0     0

errors: No known data errors
```

`zpool detach` removes single disks from a mirror vdev when enough redundancy remains.
If a single disk remains in a mirror group, that group ceases to be a mirror and becomes a stripe, risking the entire pool if that remaining disk fails.

Remove a disk from a three-way mirror group:

```
# zpool status
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 00:01:11 with 0 errors on Sat Jul 11 03:14:02 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0

errors: No known data errors
# zpool detach mypool ada2p3
# zpool status
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 00:01:11 with 0 errors on Sat Jul 11 03:14:02 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0

errors: No known data errors
```

`zpool remove` removes entire top-level vdevs from a pool.
ZFS evacuates the vdev by copying all of its allocated data to the other vdevs in the pool, then detaches the disks.
Removal works for hot spares, cache, log, special, and dedup devices, and for data vdevs that are single disks or mirrors.
Data vdevs are not removable from pools that contain a top-level RAID-Z vdev, and all top-level vdevs in the pool must use the same `ashift`.
The evacuation runs in the background and the pool stays online throughout; monitor progress with `zpool status`.
After the removal completes, ZFS keeps an in-memory table mapping the blocks of the removed vdev to their new locations.
The table is small but permanent; `zpool remove -n` estimates its memory use before starting a removal.

Remove one of the two mirror vdevs from a pool:

```
# zpool remove mypool mirror-1
# zpool status mypool
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 00:01:11 with 0 errors on Sat Jul 11 03:14:02 2026
remove: Evacuation of mirror in progress since Sat Jul 11 10:15:31 2026
        1.71G copied out of 2.32G at 111M/s, 73.71% done, 0h0m to go
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
          mirror-1  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0
            ada3p3  ONLINE       0     0     0

errors: No known data errors
# zpool status mypool
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 00:01:11 with 0 errors on Sat Jul 11 03:14:02 2026
remove: Removal of vdev 1 copied 2.32G in 0h0m, completed on Sat Jul 11 10:15:53 2026
        10.9K memory used for removed device mappings
config:

        NAME          STATE     READ WRITE CKSUM
        mypool        ONLINE       0     0     0
          mirror-0    ONLINE       0     0     0
            ada0p3    ONLINE       0     0     0
            ada1p3    ONLINE       0     0     0
          indirect-1  ONLINE       0     0     0

errors: No known data errors
```

The `indirect-1` entry is a placeholder for the removed vdev's remapped blocks and contains no disks.
Cancel an in-progress removal with `zpool remove -s`.

### RAID-Z Expansion

RAID-Z expansion grows an existing RAID-Z vdev by one disk at a time, without changing its parity level.

[NOTE]
====
RAID-Z expansion requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
Pools created on earlier releases need the `raidz_expansion` feature enabled with `zpool upgrade` before expanding.
====

To expand a RAID-Z vdev, run `zpool attach` with the name of the RAID-Z vdev as shown by `zpool status` and the new disk:

```
# zpool attach mypool raidz2-0 ada6p3
```

The expansion reflows the existing data across the enlarged set of disks in the background while the pool remains online and in use.
Add `-w` to make `zpool attach` wait until the expansion completes.
`zpool status` reports progress on the `expand:` line:

```
# zpool status mypool
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 06:14:36 with 0 errors on Sat Jul 11 04:31:19 2026
expand: expansion of raidz2-0 in progress since Sat Jul 11 09:42:12 2026
        1.83T / 5.36T copied at 186M/s, 34.14% done, 05:31:43 to go
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          raidz2-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0
            ada3p3  ONLINE       0     0     0
            ada4p3  ONLINE       0     0     0
            ada5p3  ONLINE       0     0     0
            ada6p3  ONLINE       0     0     0

errors: No known data errors
```

When the expansion finishes, the capacity of the new disk becomes available:

```
# zpool status mypool | grep expand:
expand: expanded raidz2-0 copied 5.36T in 08:23:35, on Sat Jul 11 18:05:47 2026
```

Blocks written before the expansion keep their old data-to-parity ratio and continue to occupy space accordingly.
The full capacity gain from the new disk therefore applies to data written after the expansion, while old data benefits only when rewritten, for example with crossref:zfs[zfs-zfs-rewrite,`zfs rewrite`].
Repeat the procedure to grow a vdev by several disks, attaching one at a time.

### dRAID Pools

dRAID is a variant of RAID-Z that distributes hot spare capacity across all disks in the vdev.
A crossref:zfs[zfs-term-vdev-draid,dRAID] vdev is built from internal RAID-Z groups plus optional _distributed spares_, all spread evenly over every disk.
When a disk fails, ZFS rebuilds into the distributed spare by reading from and writing to all remaining disks in parallel, completing in a fraction of the time a resilver onto a single spare disk takes.
Replacing the failed disk then rebuilds it from the distributed spare, restoring full protection.
dRAID targets pools with many disks, where RAID-Z rebuild times grow dangerously long.

The vdev type spells out the complete layout, per man:zpoolconcepts[7]:

[.programlisting]
```
draid[parity][:datad][:childrenc][:sparess]
```

_parity_ is the parity level of the internal groups, 1 to 3, defaulting to 1.
_data_ is the number of data devices per redundancy group, defaulting to 8.
_children_ is the total number of disks, serving as a cross-check when listing many devices.
_spares_ is the number of distributed hot spares, defaulting to 0.

Create a pool from a 24-disk dRAID vdev with double parity, 8 data disks per redundancy group, and 2 distributed spares:

```
# zpool create mypool draid2:8d:24c:2s ada0 ada1 ada2 ada3 ada4 ada5 ada6 ada7 ada8 ada9 ada10 ada11 ada12 ada13 ada14 ada15 ada16 ada17 ada18 ada19 ada20 ada21 ada22 ada23
```

The distributed spares appear under `spares` in `zpool status`, with names like `draid2-0-0` for the first spare of the first vdev.

dRAID trades space efficiency for rebuild speed.
Unlike RAID-Z, dRAID uses a fixed stripe width, padding smaller writes with zeros.
With the default of 8 data disks and 4 KB sectors, the minimum allocation is 32 KB, which reduces usable capacity and compression effectiveness for datasets dominated by small blocks.
The capacity of the distributed spares is also committed up front, whether or not a disk ever fails.
Pairing a dRAID pool with a crossref:zfs[zfs-zpool-special,special vdev] keeps metadata and small blocks off the wide stripes and recovers much of the lost efficiency.
For pools with a handful of disks, RAID-Z remains the better choice.

### Special Allocation Classes

Special allocation classes dedicate vdevs to specific types of pool data.
A crossref:zfs[zfs-term-vdev-special,special] vdev stores pool metadata such as indirect blocks and dnodes, and optionally the data blocks of small files.
A `dedup` vdev stores the crossref:zfs[zfs-term-deduplication,deduplication] tables.
Placing this metadata on fast devices such as NVMe mirrors speeds up metadata-heavy operations like directory traversal, `zfs list`, and deduplication lookups on pools of otherwise slower disks.

Add a mirrored special vdev to an existing pool:

```
# zpool add mypool special mirror nda0 nda1
```

New metadata allocations then go to the special vdev; existing metadata stays where it is until rewritten.

Setting the `special_small_blocks` dataset property makes the special vdev store data blocks up to the given size as well:

```
# zfs set special_small_blocks=16K mypool/projects
```

Valid values are zero, which disables storing data blocks in the special class, or a power of two from 512 bytes up to 1 MB on FreeBSD 14.x; FreeBSD 15.0 accepts values up to the maximum block size of 16 MB.
Setting the property to the dataset's `recordsize` sends all data blocks of that dataset to the special class.
When a special vdev fills up, new allocations spill back to the normal class instead of failing.

[WARNING]
====
A special vdev is not a cache.
It holds the only copy of the pool metadata allocated to it, and losing it destroys the pool.
Match the redundancy of special and dedup vdevs to the redundancy of the data vdevs, for example by using a mirror.
====

Removing a special or dedup vdev with `zpool remove` is possible, subject to the restrictions described in crossref:zfs[zfs-zpool-attach,Adding and Removing Devices].
In practice, the matching `ashift` requirement often prevents removal when the special vdev uses devices with a different sector size than the data vdevs.

### Checking the Status of a Pool

Pool status is important.
If a drive goes offline or ZFS detects a read, write, or checksum error, the corresponding error count increases.
The `status` output shows the configuration and status of each device in the pool and the status of the entire pool.
Actions to take and details about the last crossref:zfs[zfs-zpool-scrub,`scrub`] are also shown.

```
# zpool status
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 02:25:36 with 0 errors on Sat Jul 11 06:51:26 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          raidz2-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0
            ada3p3  ONLINE       0     0     0
            ada4p3  ONLINE       0     0     0
            ada5p3  ONLINE       0     0     0

errors: No known data errors
```

Options adjust the output to the task at hand:

* `-v` displays verbose data error information, printing a complete list of the errors found since the last complete pool scrub, including the names of affected files.
* `-x` displays the status of pools with errors or pools that are otherwise unavailable, hiding healthy pools.
* `-s` displays the number of slow I/O operations on each leaf vdev, meaning operations that did not complete within 30 seconds.
* `-e` displays unhealthy vdevs only, keeping the output short for pools with many devices; this flag requires FreeBSD 14.1 or later.
* `-p` displays numbers as exact, parseable values instead of rounded human-readable ones.
* `-t` displays the crossref:zfs[zfs-zpool-trim,TRIM] status of each vdev.

Refer to man:zpool-status[8] for the complete list of options.

### Clearing Errors

When detecting an error, ZFS increases the read, write, or checksum error counts.
Clear the error message and reset the counts with `zpool clear _mypool_`.
Clearing the error state can be important for automated scripts that alert the administrator when the pool encounters an error.
Without clearing old errors, the scripts may fail to report further errors.

### Replacing a Functioning Device

It may be desirable to replace one disk with a different disk.
When replacing a working disk, the process keeps the old disk online during the replacement.
The pool never enters a crossref:zfs[zfs-term-degraded,degraded] state, reducing the risk of data loss.
Running `zpool replace` copies the data from the old disk to the new one.
After the operation completes, ZFS disconnects the old disk from the vdev.
If the new disk is larger than the old disk, it may be possible to grow the zpool, using the new space.
See crossref:zfs[zfs-zpool-online,Growing a Pool].

Replace a functioning device in the pool:

```
# zpool status
  pool: mypool
 state: ONLINE
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0

errors: No known data errors
# zpool replace mypool ada1p3 ada2p3
Make sure to wait until resilvering finishes before rebooting.

When booting from the pool 'mypool', update the boot code on the newly attached disk 'ada2p3'.

Assuming GPT partitioning is used and ada0 is the new boot disk, use the following command:

        gpart bootcode -b /boot/pmbr -p /boot/gptzfsboot -i 1 ada0
# gpart bootcode -b /boot/pmbr -p /boot/gptzfsboot -i 1 ada2
# zpool status
  pool: mypool
 state: ONLINE
status: One or more devices is currently being resilvered.  The pool will
        continue to function, possibly in a degraded state.
action: Wait for the resilver to complete.
  scan: resilver in progress since Sat Jul 11 14:21:35 2026
        781M / 781M scanned, 604M / 781M issued at 101M/s
        604M resilvered, 77.39% done, 00:00:01 to go
config:

        NAME             STATE     READ WRITE CKSUM
        mypool           ONLINE       0     0     0
          mirror-0       ONLINE       0     0     0
            ada0p3       ONLINE       0     0     0
            replacing-1  ONLINE       0     0     0
              ada1p3     ONLINE       0     0     0
              ada2p3     ONLINE       0     0     0  (resilvering)

errors: No known data errors
# zpool status
  pool: mypool
 state: ONLINE
  scan: resilvered 781M in 00:00:17 with 0 errors on Sat Jul 11 14:21:52 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0

errors: No known data errors
```

On mirrored vdevs, adding `-s` to `zpool replace` or `zpool attach` performs a _sequential resilver_ instead of a healing resilver.
A sequential resilver copies the data in disk order without verifying each block checksum, restoring redundancy much sooner.
Since the copy skips checksum verification, ZFS starts a crossref:zfs[zfs-zpool-scrub,scrub] of the pool automatically after the sequential resilver completes.
Sequential resilvering works on mirror and crossref:zfs[zfs-zpool-draid,dRAID] vdevs, not on RAID-Z.
Restart an in-progress resilver from the beginning with `zpool resilver _mypool_`.

### Dealing with Failed Devices

When a disk in a pool fails, the vdev to which the disk belongs enters the crossref:zfs[zfs-term-degraded,degraded] state.
The data is still available, but with reduced performance because ZFS computes missing data from the available redundancy.
To restore the vdev to a fully functional state, replace the failed physical device.
ZFS is then instructed to begin the crossref:zfs[zfs-term-resilver,resilver] operation.
ZFS recomputes data on the failed device from available redundancy and writes it to the replacement device.
After completion, the vdev returns to crossref:zfs[zfs-term-online,online] status.

If the vdev does not have any redundancy, or if devices have failed and there is not enough redundancy to compensate, the pool enters the crossref:zfs[zfs-term-faulted,faulted] state.
Unless enough devices can reconnect, the pool becomes inoperative, requiring a data restore from backups.

When replacing a failed disk, the name of the failed disk changes to the GUID of the new disk.
A new device name parameter for `zpool replace` is not required if the replacement device has the same device name.

Replace a failed disk using `zpool replace`:

```
# zpool status
  pool: mypool
 state: DEGRADED
status: One or more devices could not be opened.  Sufficient replicas exist for
        the pool to continue functioning in a degraded state.
action: Attach the missing device and online it using 'zpool online'.
   see: https://openzfs.github.io/openzfs-docs/msg/ZFS-8000-2Q
config:

        NAME                    STATE     READ WRITE CKSUM
        mypool                  DEGRADED     0     0     0
          mirror-0              DEGRADED     0     0     0
            ada0p3              ONLINE       0     0     0
            316502962686821739  UNAVAIL      0     0     0  was /dev/ada1p3

errors: No known data errors
# zpool replace mypool 316502962686821739 ada2p3
# zpool status
  pool: mypool
 state: DEGRADED
status: One or more devices is currently being resilvered.  The pool will
        continue to function, possibly in a degraded state.
action: Wait for the resilver to complete.
  scan: resilver in progress since Sat Jul 11 14:52:21 2026
        781M / 781M scanned, 641M / 781M issued at 128M/s
        640M resilvered, 82.04% done, 00:00:01 to go
config:

        NAME                        STATE     READ WRITE CKSUM
        mypool                      DEGRADED     0     0     0
          mirror-0                  DEGRADED     0     0     0
            ada0p3                  ONLINE       0     0     0
            replacing-1             UNAVAIL      0     0     0
              15732067398082357289  UNAVAIL      0     0     0  was /dev/ada1p3/old
              ada2p3                ONLINE       0     0     0  (resilvering)

errors: No known data errors
# zpool status
  pool: mypool
 state: ONLINE
  scan: resilvered 781M in 00:00:17 with 0 errors on Sat Jul 11 14:52:38 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0

errors: No known data errors
```

### Hot Spares and Automatic Replacement with zfsd

Pools with redundant vdevs can register crossref:zfs[zfs-term-vdev-spare,hot spare] disks that stand by to replace a failed device.
A spare must be at least as large as the device it replaces.
Specify spares at pool creation time by listing them after the `spare` keyword, as in `zpool create _mypool_ mirror _ada0p3_ _ada1p3_ spare _ada3p3_`, or add them to an existing pool with `zpool add`:

```
# zpool add mypool spare ada3p3
# zpool status
  pool: mypool
 state: ONLINE
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
        spares
          ada3p3    AVAIL

errors: No known data errors
```

A spare stays idle, shown as `AVAIL`, until a device fails.
Activate a spare by hand with `zpool replace`, naming the failed device and the spare:

```
# zpool replace mypool ada1p3 ada3p3
# zpool status
  pool: mypool
 state: DEGRADED
status: One or more devices could not be opened.  Sufficient replicas exist for
        the pool to continue functioning in a degraded state.
action: Attach the missing device and online it using 'zpool online'.
   see: https://openzfs.github.io/openzfs-docs/msg/ZFS-8000-2Q
  scan: resilvered 781M in 00:00:21 with 0 errors on Sat Jul 11 09:14:33 2026
config:

        NAME          STATE     READ WRITE CKSUM
        mypool        DEGRADED     0     0     0
          mirror-0    DEGRADED     0     0     0
            ada0p3    ONLINE       0     0     0
            spare-1   DEGRADED     0     0     0
              ada1p3  UNAVAIL      0     0     0  cannot open
              ada3p3  ONLINE       0     0     0
        spares
          ada3p3      INUSE     currently in use

errors: No known data errors
```

The spare replacement is temporary by design, and the pool stays in this state until an administrator resolves it.
After physically replacing the failed disk and resilvering the new device with crossref:zfs[zfs-zpool-replace,`zpool replace`], return the spare to standby with `zpool detach _mypool_ _ada3p3_`.
To promote the spare to a permanent member of the vdev instead, detach the failed device with `zpool detach _mypool_ _ada1p3_`.

The `autoreplace` pool property, off by default, controls what happens when a new disk appears at the same physical location as a device that previously belonged to the pool.
With `autoreplace` set to `on`, ZFS replaces the old device with the new disk automatically, without requiring a `zpool replace` command:

```
# zpool set autoreplace=on mypool
```

On FreeBSD, automatic reactions to failures, including honoring `autoreplace`, are performed by man:zfsd[8], the ZFS fault management daemon in the base system.
The daemon is not enabled by default.
Enable and start it with:

```
# sysrc zfsd_enable="YES"
# service zfsd start
```

man:zfsd[8] listens for pool events and:

* Activates a hot spare when a device disappears from a redundant vdev or when a vdev becomes degraded or faulted.
* Marks a vdev as faulted when it produces more than 50 I/O errors or more than 8 delayed I/O operations in a 60 second period, then activates a hot spare.
* Marks a vdev as degraded when it produces more than 50 checksum errors in a 60 second period, then activates a hot spare.
* Brings a device back online when it reappears, triggering a resilver of the data written while it was missing.
* Replaces a missing device with a new disk that appears at the same physical location when the pool has `autoreplace` set to `on`.
* Returns hot spares to standby once the resilver of a permanent replacement completes.

[NOTE]
====
FreeBSD uses man:zfsd[8] for fault management.
The ZFS Event Daemon (ZED) found on Linux OpenZFS platforms is not part of FreeBSD.
====

Inspect the event stream that drives these decisions with `zpool events`.
Adding `-v` shows the full payload of each event, and `-f` keeps the command running, printing new events as they arrive.
ZFS also delivers these events to man:devd[8].
The rules in [.filename]#/etc/devd/zfs.conf# log them to the system log and serve as a template for custom actions, such as sending mail when a pool becomes degraded.

### Scrubbing a Pool

Routinely crossref:zfs[zfs-term-scrub,scrub] pools, ideally at least once every month.
The `scrub` operation is disk-intensive and will reduce performance while running.
Avoid high-demand periods when scheduling `scrub`, or lower its impact with the I/O scheduler tunables described in crossref:zfs[zfs-advanced-tuning,Tuning].

```
# zpool scrub mypool
# zpool status
  pool: mypool
 state: ONLINE
  scan: scrub in progress since Sat Jul 11 20:52:54 2026
        130G / 8.60T scanned at 649M/s, 116G / 8.60T issued at 580M/s
        0B repaired, 1.32% done, 04:15:41 to go
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          raidz2-0  ONLINE       0     0     0
            ada0p3  ONLINE       0     0     0
            ada1p3  ONLINE       0     0     0
            ada2p3  ONLINE       0     0     0
            ada3p3  ONLINE       0     0     0
            ada4p3  ONLINE       0     0     0
            ada5p3  ONLINE       0     0     0

errors: No known data errors
```

Pause a running scrub with `zpool scrub -p _mypool_` when it interferes with other work; running `zpool scrub _mypool_` again resumes it from where it stopped.
To cancel a scrub operation instead, run `zpool scrub -s _mypool_`.
`zpool scrub -w _mypool_` waits until the scrub completes before returning, which is useful in scripts.
After a scrub reports errors, `zpool scrub -e _mypool_` performs an _error scrub_ that re-verifies only the blocks with known errors, finishing much faster than a full scrub.
The error scrub requires OpenZFS 2.2, first shipped in FreeBSD 14.0.

man:periodic[8] can run scrubs automatically.
To scrub every pool whose last scrub is more than 35 days old, add this line to [.filename]#/etc/periodic.conf#:

[.programlisting]
```
daily_scrub_zfs_enable="YES"
```

Set `daily_scrub_zfs_default_threshold="_days_"` to change the number of days between scrubs.
man:periodic.conf[5] also describes per-pool thresholds.
Setting `daily_status_zfs_enable="YES"` adds a pool health check to the daily man:periodic[8] report.

### Self-Healing

The checksums stored with data blocks enable the file system to _self-heal_.
This feature will automatically repair data whose checksum does not match the one recorded on another device that is part of the storage pool.
For example, a mirror configuration with two disks where one drive is starting to malfunction and cannot properly store the data any more.
This is worse when the data was not accessed for a long time, as with long term archive storage.
Traditional file systems need to run commands that check and repair the data like man:fsck[8].
These commands take time, and in severe cases, an administrator has to decide which repair operation to perform.
When ZFS detects a data block with a mismatched checksum, it tries to read the data from the mirror disk.
If that disk can provide the correct data, ZFS will give that to the application and correct the data on the disk with the wrong checksum.
This happens without any interaction from a system administrator during normal pool operation.

The next example shows this self-healing behavior by creating a mirrored pool of partitions [.filename]#/dev/ada0p1# and [.filename]#/dev/ada1p1#.

```
# zpool create healer mirror /dev/ada0p1 /dev/ada1p1
# zpool status healer
  pool: healer
 state: ONLINE
config:

    NAME        STATE     READ WRITE CKSUM
    healer      ONLINE       0     0     0
      mirror-0  ONLINE       0     0     0
       ada0p1   ONLINE       0     0     0
       ada1p1   ONLINE       0     0     0

errors: No known data errors
# zpool list
NAME     SIZE  ALLOC   FREE  CKPOINT  EXPANDSZ   FRAG    CAP  DEDUP    HEALTH  ALTROOT
healer   960M   111K   960M        -         -     0%     0%  1.00x    ONLINE  -
```

Copy some important data to the pool to protect from data errors using the self-healing feature and create a checksum of the pool for later comparison.

```
# cp /some/important/data /healer
# zpool list
NAME     SIZE  ALLOC   FREE  CKPOINT  EXPANDSZ   FRAG    CAP  DEDUP    HEALTH  ALTROOT
healer   960M  67.7M   892M        -         -     0%     7%  1.00x    ONLINE  -
# sha1 /healer > checksum.txt
# cat checksum.txt
SHA1 (/healer) = 2753eff56d77d9a536ece6694bf0a82740344d1f
```

Simulate data corruption by writing random data to the beginning of one of the disks in the mirror.
To keep ZFS from healing the data when detected, export the pool before the corruption and import it again afterwards.

[WARNING]
====
This is a dangerous operation that can destroy vital data, shown here for demonstration alone.
*Do not try* it during normal operation of a storage pool.
Nor should this intentional corruption example run on any disk with a file system not using ZFS on another partition in it.
Do not use any other disk device names other than the ones that are part of the pool.
Ensure proper backups of the pool exist and test them before running the command!
====

```
# zpool export healer
# dd if=/dev/random of=/dev/ada1p1 bs=1m count=200
200+0 records in
200+0 records out
209715200 bytes transferred in 62.992162 secs (3329227 bytes/sec)
# zpool import healer
```

The pool status shows that one device has experienced an error.
Note that applications reading data from the pool did not receive any incorrect data.
ZFS provided data from the [.filename]#ada0p1# device with the correct checksums.
To find the device with the wrong checksum, look for one whose `CKSUM` column contains a nonzero value.

```
# zpool status healer
  pool: healer
 state: ONLINE
status: One or more devices has experienced an unrecoverable error.  An
        attempt was made to correct the error.  Applications are unaffected.
action: Determine if the device needs to be replaced, and clear the errors
        using 'zpool clear' or replace the device with 'zpool replace'.
   see: https://openzfs.github.io/openzfs-docs/msg/ZFS-8000-9P
config:

    NAME        STATE     READ WRITE CKSUM
    healer      ONLINE       0     0     0
      mirror-0  ONLINE       0     0     0
       ada0p1   ONLINE       0     0     0
       ada1p1   ONLINE       0     0     1

errors: No known data errors
```

ZFS detected the error and handled it by using the redundancy present in the unaffected [.filename]#ada0p1# mirror device.
A checksum comparison with the original one will reveal whether the pool is consistent again.

```
# sha1 /healer >> checksum.txt
# cat checksum.txt
SHA1 (/healer) = 2753eff56d77d9a536ece6694bf0a82740344d1f
SHA1 (/healer) = 2753eff56d77d9a536ece6694bf0a82740344d1f
```

Generate checksums before and after the intentional tampering while the pool data still matches.
This shows how ZFS is capable of detecting and correcting any errors automatically when the checksums differ.
Note this is possible with enough redundancy present in the pool.
A pool consisting of a single device has no self-healing capabilities.
That is also the reason why checksums are so important in ZFS; do not disable them for any reason.
ZFS requires no man:fsck[8] or similar file system consistency check program to detect and correct this, and keeps the pool available while there is a problem.
A scrub operation is now required to overwrite the corrupted data on [.filename]#ada1p1#.

```
# zpool scrub healer
# zpool status healer
  pool: healer
 state: ONLINE
status: One or more devices has experienced an unrecoverable error.  An
        attempt was made to correct the error.  Applications are unaffected.
action: Determine if the device needs to be replaced, and clear the errors
        using 'zpool clear' or replace the device with 'zpool replace'.
   see: https://openzfs.github.io/openzfs-docs/msg/ZFS-8000-9P
  scan: scrub in progress since Sat Jul 11 10:34:02 2026
        40.8M scanned at 20.4M/s, 24.9M issued at 12.4M/s, 67.0M total
        9.63M repaired, 37.16% done, 00:00:03 to go
config:

    NAME        STATE     READ WRITE CKSUM
    healer      ONLINE       0     0     0
      mirror-0  ONLINE       0     0     0
       ada0p1   ONLINE       0     0     0
       ada1p1   ONLINE       0     0   627  (repairing)

errors: No known data errors
```

The scrub operation reads data from [.filename]#ada0p1# and rewrites any data with a wrong checksum on [.filename]#ada1p1#, shown by the `(repairing)` output from `zpool status`.
After the operation is complete, the pool status changes to:

```
# zpool status healer
  pool: healer
 state: ONLINE
status: One or more devices has experienced an unrecoverable error.  An
        attempt was made to correct the error.  Applications are unaffected.
action: Determine if the device needs to be replaced, and clear the errors
        using 'zpool clear' or replace the device with 'zpool replace'.
   see: https://openzfs.github.io/openzfs-docs/msg/ZFS-8000-9P
  scan: scrub repaired 66.5M in 00:00:06 with 0 errors on Sat Jul 11 10:34:08 2026
config:

    NAME        STATE     READ WRITE CKSUM
    healer      ONLINE       0     0     0
      mirror-0  ONLINE       0     0     0
       ada0p1   ONLINE       0     0     0
       ada1p1   ONLINE       0     0 2.72K

errors: No known data errors
```

After the scrubbing operation completes with all the data synchronized from
[.filename]#ada0p1# to [.filename]#ada1p1#, crossref:zfs[zfs-zpool-clear,clear] the error messages from the pool status by running `zpool clear`.

```
# zpool clear healer
# zpool status healer
  pool: healer
 state: ONLINE
  scan: scrub repaired 66.5M in 00:00:06 with 0 errors on Sat Jul 11 10:34:08 2026
config:

    NAME        STATE     READ WRITE CKSUM
    healer      ONLINE       0     0     0
      mirror-0  ONLINE       0     0     0
       ada0p1   ONLINE       0     0     0
       ada1p1   ONLINE       0     0     0

errors: No known data errors
```

The pool is now back to a fully working state, with all error counts now zero.

### TRIM and Initialization

Solid state drives and thinly provisioned storage perform best when ZFS tells them which blocks are no longer in use.
`zpool trim` passes that information to every device in the pool that supports the TRIM or UNMAP commands:

```
# zpool trim mypool
```

Trim a single device by naming it after the pool, as in `zpool trim mypool nda0p3`.
`zpool trim -w` waits until trimming completes, `-c` cancels a running trim, and `-s` suspends it; running `zpool trim` again resumes a suspended trim.
On devices that support it, `zpool trim --secure` requests a secure TRIM, where the device guarantees erasing the data stored on the trimmed blocks.

`zpool status -t` shows the trim progress for each device:

```
# zpool status -t mypool
  pool: mypool
 state: ONLINE
  scan: scrub repaired 0B in 00:12:33 with 0 errors on Sat Jul 11 03:31:11 2026
config:

    NAME        STATE     READ WRITE CKSUM
    mypool      ONLINE       0     0     0
      mirror-0  ONLINE       0     0     0
        nda0p3  ONLINE       0     0     0  (23% trimmed, started at Sat Jul 11 09:15:04 2026)
        nda1p3  ONLINE       0     0     0  (22% trimmed, started at Sat Jul 11 09:15:04 2026)

errors: No known data errors
```

Setting the `autotrim` pool property to `on` makes ZFS issue small TRIM commands continuously as the pool frees space:

```
# zpool set autotrim=on mypool
```

Automatic trimming skips small freed regions and puts a constant extra load on the devices.
For most systems, leaving `autotrim` off and running a full `zpool trim` on a schedule gives better results.
On FreeBSD 14.1 and later, man:periodic[8] runs such a trim daily when [.filename]#/etc/periodic.conf# contains `daily_trim_zfs_enable="YES"`.

`zpool initialize` is the counterpart of trimming: it writes a pattern to all unallocated space on the specified devices, or on every eligible device in the pool when given no device names.
This forces the backing storage to allocate the space up front, avoiding first-write latency on thinly provisioned virtual disks, and exercises new devices before trusting them with data.

```
# zpool initialize mypool
```

As with trimming, `-c` cancels an initialization, `-s` suspends it, and `-w` waits for it to finish; `-u` removes the initialization state from the devices.
See man:zpool-trim[8] and man:zpool-initialize[8] for details.

### Pool Checkpoints

`zpool checkpoint` saves the state of the entire pool, including every dataset and the pool configuration, so that a later rewind returns the pool to the exact state it had when creating the checkpoint.
Create a checkpoint before risky administrative operations such as upgrading the operating system, enabling new pool features, or reorganizing datasets:

```
# zpool checkpoint mypool
```

A pool holds at most one checkpoint at a time.
The `CKPOINT` column of `zpool list` shows how much space the checkpoint consumes as the pool diverges from the saved state:

```
# zpool list mypool
NAME     SIZE  ALLOC   FREE  CKPOINT  EXPANDSZ   FRAG    CAP  DEDUP    HEALTH  ALTROOT
mypool  4.50T  1.42T  3.08T     221M         -     4%    31%  1.00x    ONLINE  -
```

To rewind, export the pool and import it again with `--rewind-to-checkpoint`:

```
# zpool export mypool
# zpool import --rewind-to-checkpoint mypool
```

Rewinding discards every change made to the pool after creating the checkpoint, including newer snapshots and property changes.
Discard a checkpoint that is no longer needed to release the space it holds; `-w` waits until the discard completes:

```
# zpool checkpoint -d -w mypool
```

While a checkpoint exists, ZFS refuses operations that change the pool structure: `zpool remove`, `zpool attach`, `zpool detach`, `zpool split`, and `zpool reguid`.
Space freed after creating the checkpoint is not reclaimed until the checkpoint is discarded, so a long-lived checkpoint on a busy pool can fill it up.

[NOTE]
====
A checkpoint is not a replacement for crossref:zfs[zfs-zfs-snapshot,snapshots] or backups.
It protects against administrative mistakes for a short period, lives on the same disks as the pool, and rewinding discards everything written after its creation.
====

See man:zpool-checkpoint[8] for details.

### Growing a Pool

The smallest device in each vdev limits the usable size of a redundant pool.
Replace the smallest device with a larger device.
After completing a crossref:zfs[zfs-zpool-replace,replace] or
crossref:zfs[zfs-term-resilver,resilver] operation, the pool can grow to use the capacity of the new device.
For example, consider a mirror of a 1 TB drive and a 2 TB drive.
The usable space is 1 TB.
When replacing the 1 TB drive with another 2 TB drive, the resilvering process copies the existing data onto the new drive.
As both of the devices now have 2 TB capacity, the mirror's available space grows to 2 TB.

The pool does not use the new capacity automatically by default.
Set the `autoexpand` pool property to `on` before replacing the devices and the pool grows as soon as the last smaller device leaves the vdev:

```
# zpool set autoexpand=on mypool
```

Otherwise, start expansion by using `zpool online -e` on each device.
After expanding all devices, the extra space becomes available to the pool.

To grow a RAID-Z vdev by adding a disk instead of replacing the existing ones, see crossref:zfs[zfs-zpool-raidz-expansion,RAID-Z Expansion].

### Importing and Exporting Pools

_Export_ pools before moving them to another system.
ZFS unmounts all datasets, marking each device as exported but still locked to prevent use by other disks.
This allows pools to be _imported_ on other machines, other operating systems that support ZFS, and even different hardware architectures (with some caveats, see man:zpool[8]).
When a dataset has open files, use `zpool export -f` to force exporting the pool.
Use this with caution.
The datasets are forcibly unmounted, potentially resulting in unexpected behavior by the applications which had open files on those datasets.

Export a pool that is not in use:

```
# zpool export mypool
```

Importing a pool automatically mounts the datasets.
If this is undesired behavior, use `zpool import -N` to prevent it.
`zpool import -o` sets temporary properties for this specific import.
`zpool import -o altroot=` allows importing a pool with a base mount point instead of the root of the file system.
If the pool was last used on a different system and was not properly exported, force the import using `zpool import -f`.
`zpool import -a` imports all pools that do not appear to be in use by another system.

man:zpool-import[8] also provides options for recovering damaged pools.
`zpool import -F` attempts to rewind the pool to an earlier transaction group when the most recent ones are damaged, discarding the last few seconds of writes.
`zpool import -m` allows importing a pool whose dedicated log device is missing.
`zpool import -o readonly=on` imports the pool read-only, preventing all writes, which is useful for forensics or when rescuing data from a failing pool.
`zpool import -R /mnt` combines `altroot=/mnt` with `cachefile=none`, keeping a rescue import from disturbing the mount paths and the pool cache of the running system.

List all available pools for import:

```
# zpool import
   pool: mypool
     id: 9930174748043525076
  state: ONLINE
 action: The pool can be imported using its name or numeric identifier.
 config:

        mypool    ONLINE
          ada0p1  ONLINE
```

Import the pool with an alternative root directory:

```
# zpool import -o altroot=/mnt mypool
# zfs list
NAME                 USED  AVAIL  REFER  MOUNTPOINT
mypool               110K  47.0G    31K  /mnt/mypool
```

At boot, the ZFS startup scripts enabled by `zfs_enable="YES"` in [.filename]#/etc/rc.conf# import every pool recorded in [.filename]#/etc/zfs/zpool.cache#.
Importing a pool adds it to that cache file automatically; the `cachefile` pool property controls this behavior.
Pools imported with `cachefile=none` do not come back automatically after a reboot.

#### Importing a GELI-Encrypted Pool

The `Encrypt Disks` option of the FreeBSD installer encrypts the pool's partitions with man:geli[8], described in crossref:disks[disks-encrypting-geli,"Encrypting Disk Partitions"], rather than with crossref:zfs[zfs-native-encryption,ZFS native encryption].
On the installed system the loader prompts for the passphrase and attaches the providers before mounting the root pool, but ZFS itself knows nothing about the encryption: when booting from rescue media or moving the disks to another host, `zpool import` does not find the pool until the GELI providers are attached.

Attach the encrypted [.filename]#freebsd-zfs# partition of every disk in the pool, supplying the passphrase, then import the pool:

```
# geli attach ada0p4
Enter passphrase:
# zpool import -f -R /mnt zroot
```

Use `gpart show` to identify the [.filename]#freebsd-zfs# partitions; with the default installer layout the encrypted partition is [.filename]#p4#.
Systems installed with the legacy layout, which keeps a separate unencrypted boot pool, additionally store a key file in [.filename]#/boot/encryption.key# on that pool; attach those providers with `geli attach -k /path/to/encryption.key`.

### Upgrading a Storage Pool

After upgrading FreeBSD, or if importing a pool from a system using an older version, manually upgrade the pool to make new on-disk features available.
Consider whether the pool may ever need importing on an older system before upgrading.
Upgrading is a one-way process.
Upgrading older pools is possible, but downgrading pools with newer features is not.

Pools do not carry a single version number anymore.
Instead, each on-disk format change is an individual _feature flag_, described in man:zpool-features[7].
A feature is _enabled_ when the pool allows its use and becomes _active_ once the pool stores data that depends on it.
An enabled but inactive feature does not affect compatibility.
Once a feature is active, software without support for it can no longer import the pool, although pools whose active features are all "read-only compatible" still allow read-only imports.

`zpool status` reports when supported features are not enabled on a pool:

```
# zpool status mypool
  pool: mypool
 state: ONLINE
status: Some supported and requested features are not enabled on the pool.
        The pool can still be used, but some features are unavailable.
action: Enable all features using 'zpool upgrade'. Once this is done,
        the pool may no longer be accessible by software that does not support
        the features. See zpool-features(7) for details.
  scan: scrub repaired 0B in 00:11:03 with 0 errors on Sat Jul 11 03:15:41 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          mirror-0  ONLINE       0     0     0
            ada0p1  ONLINE       0     0     0
            ada1p1  ONLINE       0     0     0

errors: No known data errors
```

Running `zpool upgrade` without arguments lists every pool with disabled features:

```
# zpool upgrade
This system supports ZFS pool feature flags.

Some supported features are not enabled on the following pools. Once a
feature is enabled the pool may become incompatible with software
that does not support the feature. See zpool-features(7) for details.

Note that the pool 'compatibility' feature can be used to inhibit
feature upgrades.

POOL  FEATURE
---------------
mypool
      zilsaxattr
      head_errlog
      blake3
      block_cloning
      vdev_zaps_v2
```

Use `zpool upgrade -v` to list every feature the running system supports, together with the legacy version numbers.
Enable all supported features on a pool:

```
# zpool upgrade mypool
This system supports ZFS pool feature flags.

Enabled the following features on 'mypool':
  zilsaxattr
  head_errlog
  blake3
  block_cloning
  vdev_zaps_v2
```

Pools that must stay importable on systems running older ZFS software can restrict which features `zpool create` and `zpool upgrade` enable through the `compatibility` pool property:

```
# zpool create -o compatibility=openzfs-2.1-freebsd mypool mirror /dev/ada0p1 /dev/ada1p1
```

Setting the property on an existing pool with `zpool set` works as well.
Each named feature set corresponds to a file in [.filename]#/usr/share/zfs/compatibility.d#, and the default value `off` allows every feature.
Setting the property does not disable features that are already enabled.

[WARNING]
====
Update the boot code on systems that boot from a pool to support the new pool features.
Use `gpart bootcode` on the partition that contains the boot code.
Two types of bootcode are available, depending on the way the system boots: GPT (the most common option) and EFI (for more modern systems).

For legacy boot using GPT, use the following command:

```
# gpart bootcode -b /boot/pmbr -p /boot/gptzfsboot -i 1 ada1
```

For systems using EFI to boot, execute the following command:

```
# mount -t msdosfs /dev/ada1p1 /boot/efi
# cp /boot/loader.efi /boot/efi/efi/boot/BOOTX64.efi
# cp /boot/loader.efi /boot/efi/efi/freebsd/loader.efi
```

These instructions apply to amd64 systems.
Depending on the architecture, the file has a different name.
Refer to man:uefi[8] to find the names of the architecture-specific files.

Apply the bootcode to all bootable disks in the pool.
See man:gpart[8] for more information.
====

### Displaying Recorded Pool History

ZFS records commands that change the pool, including creating datasets, changing properties, or replacing a disk.
Reviewing history about a pool's creation is useful, as is checking which user performed a specific action and when.
History is not kept in a log file, but is part of the pool itself.
The command to review this history is aptly named `zpool history`:

```
# zpool history
History for 'tank':
2026-07-11.10:24:05 zpool create tank mirror /dev/ada0p1 /dev/ada1p1
2026-07-11.18:50:58 zfs set atime=off tank
2026-07-11.18:51:09 zfs set checksum=fletcher4 tank
2026-07-11.18:51:18 zfs create tank/backup
```

The output shows `zpool` and `zfs` commands altering the pool in some way along with a timestamp.
Commands like `zfs list` are not included.
When specifying no pool name, ZFS displays history of all pools.

`zpool history` can show even more information when providing the options `-i` or `-l`.
`-i` displays user-initiated events as well as internally logged ZFS events.

```
# zpool history -i
History for 'tank':
2026-07-11.10:24:05 [txg:5] create pool version 5000; software version zfs-2.2.7-FreeBSD_gd75f9ee8b; uts myzfsbox 14.3-RELEASE 1403000 amd64
2026-07-11.18:50:53 [txg:50] set tank (21) atime=0
2026-07-11.18:50:58 zfs set atime=off tank
2026-07-11.18:51:04 [txg:53] set tank (21) checksum=7
2026-07-11.18:51:09 zfs set checksum=fletcher4 tank
2026-07-11.18:51:13 [txg:55] create tank/backup (39)
2026-07-11.18:51:18 zfs create tank/backup
```

Show more details by adding `-l`.
Showing history records in a long format, including information like the name of the user who issued the command and the hostname on which the change happened.

```
# zpool history -l
History for 'tank':
2026-07-11.10:24:05 zpool create tank mirror /dev/ada0p1 /dev/ada1p1 [user 0 (root) on myzfsbox:global]
2026-07-11.18:50:58 zfs set atime=off tank [user 0 (root) on myzfsbox:global]
2026-07-11.18:51:09 zfs set checksum=fletcher4 tank [user 0 (root) on myzfsbox:global]
2026-07-11.18:51:18 zfs create tank/backup [user 0 (root) on myzfsbox:global]
```

The output shows that the `root` user created the mirrored pool with disks [.filename]#/dev/ada0p1# and [.filename]#/dev/ada1p1#.
The hostname `myzfsbox` is also shown with each command.
The hostname display becomes important when exporting the pool from one system and importing on another.
It's possible to distinguish the commands issued on the other system by the hostname recorded for each command.

Combine both options to `zpool history` to give the most detailed information possible for any given pool.
Pool history provides valuable information when tracking down the actions performed or when needing more detailed output for debugging.

### Performance Monitoring

A built-in monitoring system can display pool I/O statistics in real time.
It shows the amount of free and used space on the pool, read and write operations performed per second, and I/O bandwidth used.
By default, ZFS monitors and displays all pools in the system.
Provide a pool name to limit monitoring to that pool.
A basic example:

```
# zpool iostat
               capacity     operations    bandwidth
pool        alloc   free   read  write   read  write
----------  -----  -----  -----  -----  -----  -----
data         288G  1.53T      2     11  11.3K  57.1K
```

To continuously see I/O activity, specify a number as the last parameter, indicating an interval in seconds to wait between updates.
The next statistic line prints after each interval.
Press kbd:[Ctrl+C] to stop this continuous monitoring.
Give a second number on the command line after the interval to specify the total number of statistics to display.

Display even more detailed I/O statistics with `-v`.
Each device in the pool appears with a statistics line.
This is useful for seeing read and write operations performed on each device, and can help determine if any individual device is slowing down the pool.
This example shows a mirrored pool with two devices:

```
# zpool iostat -v
                            capacity     operations    bandwidth
pool                     alloc   free   read  write   read  write
-----------------------  -----  -----  -----  -----  -----  -----
data                      288G  1.53T      2     12  9.23K  61.5K
  mirror                  288G  1.53T      2     12  9.23K  61.5K
    ada1p1                   -      -      0      4  5.61K  61.7K
    ada2p1                   -      -      1      4  5.04K  61.7K
-----------------------  -----  -----  -----  -----  -----  -----
```

`zpool iostat` offers several deeper views of the I/O pipeline.
`-l` adds average latency columns, splitting the total wait time into disk time and time spent in the various I/O queues.
`-q` shows the number of pending and active operations in each per-vdev queue.
`-w` prints full latency histograms, and `-r` prints request size histograms for each leaf vdev.

The latency columns of `-l` make it easy to spot a single slow disk dragging down a whole vdev:

```
# zpool iostat -lv data
              capacity     operations     bandwidth    total_wait     disk_wait    syncq_wait    asyncq_wait  scrub   trim  rebuild
pool        alloc   free   read  write   read  write   read  write   read  write   read  write   read  write   wait   wait     wait
----------  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -------
data         288G  1.53T    156    212  19.4M  26.6M   14ms  186ms    5ms  184ms    1us    2us    8ms    2ms      -      -        -
  mirror-0   288G  1.53T    156    212  19.4M  26.6M   14ms  186ms    5ms  184ms    1us    2us    8ms    2ms      -      -        -
    ada1p1      -      -     79    106   9.7M  13.3M    3ms    5ms    3ms    4ms    1us    2us    1ms    1ms      -      -        -
    ada2p1      -      -     77    106   9.7M  13.3M  212ms  187ms  208ms  183ms    1us    2us   15ms    3ms      -      -        -
----------  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -----  -------
```

In this example, [.filename]#ada2p1# needs hundreds of milliseconds of disk time for I/O that its mirror partner [.filename]#ada1p1# completes in single-digit milliseconds, while both handle a similar number of operations.
A write to the mirror only completes when the slowest member finishes, so the write latency of the whole vdev tracks [.filename]#ada2p1#.
High latency at normal operation counts, without read, write, or checksum errors in `zpool status`, often indicates a disk that retries internally and is a candidate for replacement.

Scripts that must wait for background pool activity to finish can block on `zpool wait`:

```
# zpool wait -t scrub,resilver mypool
```

The command returns once none of the named activities, such as `scrub`, `resilver`, `trim`, or `remove`, are in progress.
See man:zpool-wait[8] for the full list of activities.

[NOTE]
====
`zpool status`, `zpool list`, `zpool get`, and `zfs list` accept `-j` to produce JSON output, which is more robust for scripts to parse than the human-readable tables.
JSON output requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
====

### Splitting a Storage Pool

ZFS can split a pool consisting of one or more mirror vdevs into two pools.
Unless otherwise specified, ZFS detaches the last member of each mirror and creates a new pool containing the same data.
Be sure to make a dry run of the operation with `-n` first.
This displays the details of the requested operation without actually performing it.
This helps confirm that the operation will do what the user intends.

## `zfs` Administration

The `zfs` utility can create, destroy, and manage all existing ZFS datasets within a pool.
To manage the pool itself, use crossref:zfs[zfs-zpool,`zpool`].

### Creating and Destroying Datasets

Unlike traditional disks and volume managers, space in ZFS is _not_ preallocated.
With traditional file systems, after partitioning and assigning the space, there is no way to add a new file system without adding a new disk.
With ZFS, creating new file systems is possible at any time.
Each crossref:zfs[zfs-term-dataset,_dataset_] has properties including features like compression, deduplication, caching, and quotas, as well as other useful properties like readonly, case sensitivity, network file sharing, and a mount point.
Nesting datasets within each other is possible and child datasets will inherit properties from their ancestors.
crossref:zfs[zfs-zfs-allow,Delegate], crossref:zfs[zfs-zfs-send,replicate],
crossref:zfs[zfs-zfs-snapshot,snapshot], crossref:zfs[zfs-zfs-jail,jail] allows administering and destroying each dataset as a unit.
Creating a separate dataset for each different type or set of files has advantages.
The drawbacks to having a large number of datasets are that some commands like `zfs list` will be slower, and that mounting of hundreds or even thousands of datasets will slow the FreeBSD boot process.

Create a new dataset and enable crossref:zfs[zfs-term-compression-lz4,LZ4 compression] on it:

```
# zfs list
NAME                  USED  AVAIL  REFER  MOUNTPOINT
mypool                781M  93.2G   144K  none
mypool/ROOT           777M  93.2G   144K  none
mypool/ROOT/default   777M  93.2G   777M  /
mypool/tmp            176K  93.2G   176K  /tmp
mypool/usr            616K  93.2G   144K  /usr
mypool/usr/home       184K  93.2G   184K  /usr/home
mypool/usr/ports      144K  93.2G   144K  /usr/ports
mypool/usr/src        144K  93.2G   144K  /usr/src
mypool/var           1.20M  93.2G   608K  /var
mypool/var/crash      148K  93.2G   148K  /var/crash
mypool/var/log        178K  93.2G   178K  /var/log
mypool/var/mail       144K  93.2G   144K  /var/mail
mypool/var/tmp        152K  93.2G   152K  /var/tmp
# zfs create -o compress=lz4 mypool/usr/mydataset
# zfs list
NAME                   USED  AVAIL  REFER  MOUNTPOINT
mypool                 781M  93.2G   144K  none
mypool/ROOT            777M  93.2G   144K  none
mypool/ROOT/default    777M  93.2G   777M  /
mypool/tmp             176K  93.2G   176K  /tmp
mypool/usr             704K  93.2G   144K  /usr
mypool/usr/home        184K  93.2G   184K  /usr/home
mypool/usr/mydataset  87.5K  93.2G  87.5K  /usr/mydataset
mypool/usr/ports       144K  93.2G   144K  /usr/ports
mypool/usr/src         144K  93.2G   144K  /usr/src
mypool/var            1.20M  93.2G   610K  /var
mypool/var/crash       148K  93.2G   148K  /var/crash
mypool/var/log         178K  93.2G   178K  /var/log
mypool/var/mail        144K  93.2G   144K  /var/mail
mypool/var/tmp         152K  93.2G   152K  /var/tmp
```

Destroying a dataset is much quicker than deleting the files on the dataset, as it does not involve scanning the files and updating the corresponding metadata.

Destroy the created dataset:

```
# zfs list
NAME                   USED  AVAIL  REFER  MOUNTPOINT
mypool                 880M  93.1G   144K  none
mypool/ROOT            777M  93.1G   144K  none
mypool/ROOT/default    777M  93.1G   777M  /
mypool/tmp             176K  93.1G   176K  /tmp
mypool/usr             101M  93.1G   144K  /usr
mypool/usr/home        184K  93.1G   184K  /usr/home
mypool/usr/mydataset   100M  93.1G   100M  /usr/mydataset
mypool/usr/ports       144K  93.1G   144K  /usr/ports
mypool/usr/src         144K  93.1G   144K  /usr/src
mypool/var            1.20M  93.1G   610K  /var
mypool/var/crash       148K  93.1G   148K  /var/crash
mypool/var/log         178K  93.1G   178K  /var/log
mypool/var/mail        144K  93.1G   144K  /var/mail
mypool/var/tmp         152K  93.1G   152K  /var/tmp
# zfs destroy mypool/usr/mydataset
# zfs list
NAME                  USED  AVAIL  REFER  MOUNTPOINT
mypool                781M  93.2G   144K  none
mypool/ROOT           777M  93.2G   144K  none
mypool/ROOT/default   777M  93.2G   777M  /
mypool/tmp            176K  93.2G   176K  /tmp
mypool/usr            616K  93.2G   144K  /usr
mypool/usr/home       184K  93.2G   184K  /usr/home
mypool/usr/ports      144K  93.2G   144K  /usr/ports
mypool/usr/src        144K  93.2G   144K  /usr/src
mypool/var           1.21M  93.2G   612K  /var
mypool/var/crash      148K  93.2G   148K  /var/crash
mypool/var/log        178K  93.2G   178K  /var/log
mypool/var/mail       144K  93.2G   144K  /var/mail
mypool/var/tmp        152K  93.2G   152K  /var/tmp
```

In modern versions of ZFS, `zfs destroy` is asynchronous, and the free space might take minutes to appear in the pool.
Use `zpool get freeing _poolname_` to see the `freeing` property, which shows how much space remains to reclaim in the background.
Use `zpool wait -t free _poolname_` to wait until the background freeing completes.
If there are child datasets, like crossref:zfs[zfs-term-snapshot,snapshots] or other datasets, destroying the parent is impossible.
To destroy a dataset and its children, use `-r` to recursively destroy the dataset and its children.
Use `-n -v` to list datasets and snapshots destroyed by this operation, without actually destroying anything.
Space reclaimed by destroying snapshots is also shown.

### Creating and Destroying Volumes

A volume is a special dataset type.
Rather than mounting as a file system, expose it as a block device under [.filename]#/dev/zvol/poolname/dataset#.
This allows using the volume for other file systems, to back the disks of a virtual machine, or to make it available to other network hosts using protocols like iSCSI or HAST.

Format a volume with any file system or without a file system to store raw data.
To the user, a volume appears to be a regular disk.
Putting ordinary file systems on these _zvols_ provides features that ordinary disks or file systems do not have.
For example, using the compression property on a 250 MB volume allows creation of a compressed FAT file system.

```
# zfs create -V 250m -o compression=on tank/fat32
# zfs list tank
NAME USED AVAIL REFER MOUNTPOINT
tank 258M  670M   31K /tank
# newfs_msdos -F32 /dev/zvol/tank/fat32
# mount -t msdosfs /dev/zvol/tank/fat32 /mnt
# df -h /mnt | grep fat32
Filesystem           Size Used Avail Capacity Mounted on
/dev/zvol/tank/fat32 249M  24k  249M     0%   /mnt
# mount | grep fat32
/dev/zvol/tank/fat32 on /mnt (msdosfs, local)
```

Creating a volume reserves enough space in the pool to hold the full volume size.
To skip that reservation, create a _sparse volume_, also known as a thin provisioned volume, with `-s`:

```
# zfs create -s -V 250g tank/bigdisk
```

Sparse volumes allow committing more space than the pool actually has.
Writes to a sparse volume can fail with `ENOSPC` when the pool runs low on space, so use sparse volumes only where the consumer of the volume tolerates write errors.

The `volmode` property controls how ZFS exposes a volume to the operating system.
Setting it to `full` exposes the volume as a GEOM provider with maximal functionality, and `geom` is an alias for `full`.
Setting it to `dev` exposes the volume as a plain device node, hiding any partitions it contains.
Volumes with `volmode` set to `none` are not exposed outside ZFS at all, but still support snapshots, clones, and replication, making them useful as replication targets.
The property defaults to `default`, which defers to the system-wide `zvol_volmode` tunable described in man:zfs[4].

Volumes work well as virtual disks for man:bhyve[8] virtual machines and as backing storage for iSCSI extents: declare the volume device as a LUN in man:ctl.conf[5] and serve it with man:ctld[8].

[WARNING]
====
Do not place swap space on ZFS volumes.
When the system is low on memory, ZFS itself needs memory to complete the write that would release memory, and the system can deadlock.
See the upstream OpenZFS issue link:https://github.com/openzfs/zfs/issues/7734[openzfs/zfs#7734] for details.
Use a dedicated swap partition instead.
====

Destroying a volume is much the same as destroying a regular file system dataset.
The operation is nearly instantaneous, but it may take minutes to reclaim the free space in the background.

### Renaming a Dataset

To change the name of a dataset, use `zfs rename`.
To change the parent of a dataset, use this command as well.
Renaming a dataset to have a different parent dataset will change the value of those properties inherited from the parent dataset.
Renaming a dataset unmounts then remounts it in the new location (inherited from the new parent dataset).
To prevent this behavior, use `-u`.

Rename a dataset and move it to be under a different parent dataset:

```
# zfs list
NAME                   USED  AVAIL  REFER  MOUNTPOINT
mypool                 780M  93.2G   144K  none
mypool/ROOT            777M  93.2G   144K  none
mypool/ROOT/default    777M  93.2G   777M  /
mypool/tmp             176K  93.2G   176K  /tmp
mypool/usr             704K  93.2G   144K  /usr
mypool/usr/home        184K  93.2G   184K  /usr/home
mypool/usr/mydataset  87.5K  93.2G  87.5K  /usr/mydataset
mypool/usr/ports       144K  93.2G   144K  /usr/ports
mypool/usr/src         144K  93.2G   144K  /usr/src
mypool/var            1.21M  93.2G   614K  /var
mypool/var/crash       148K  93.2G   148K  /var/crash
mypool/var/log         178K  93.2G   178K  /var/log
mypool/var/mail        144K  93.2G   144K  /var/mail
mypool/var/tmp         152K  93.2G   152K  /var/tmp
# zfs rename mypool/usr/mydataset mypool/var/newname
# zfs list
NAME                  USED  AVAIL  REFER  MOUNTPOINT
mypool                780M  93.2G   144K  none
mypool/ROOT           777M  93.2G   144K  none
mypool/ROOT/default   777M  93.2G   777M  /
mypool/tmp            176K  93.2G   176K  /tmp
mypool/usr            616K  93.2G   144K  /usr
mypool/usr/home       184K  93.2G   184K  /usr/home
mypool/usr/ports      144K  93.2G   144K  /usr/ports
mypool/usr/src        144K  93.2G   144K  /usr/src
mypool/var           1.29M  93.2G   614K  /var
mypool/var/crash      148K  93.2G   148K  /var/crash
mypool/var/log        178K  93.2G   178K  /var/log
mypool/var/mail       144K  93.2G   144K  /var/mail
mypool/var/newname   87.5K  93.2G  87.5K  /var/newname
mypool/var/tmp        152K  93.2G   152K  /var/tmp
```

Renaming snapshots uses the same command.
Due to the nature of snapshots, rename cannot change their parent dataset.
To rename a recursive snapshot, specify `-r`; this will also rename all snapshots with the same name in child datasets.

```
# zfs list -t snapshot
NAME                                USED  AVAIL  REFER  MOUNTPOINT
mypool/var/newname@first_snapshot      0      -  87.5K  -
# zfs rename mypool/var/newname@first_snapshot new_snapshot_name
# zfs list -t snapshot
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool/var/newname@new_snapshot_name      0      -  87.5K  -
```

### Setting Dataset Properties

Each ZFS dataset has properties that control its behavior.
Most properties are automatically inherited from the parent dataset, but can be overridden locally.
Set a property on a dataset with `zfs set _property=value dataset_`.
Most properties have a limited set of valid values, `zfs get` will display each possible property and valid values.
Using `zfs inherit` reverts most properties to their inherited values.
User-defined properties are also possible.
They become part of the dataset configuration and provide further information about the dataset or its contents.
To distinguish these custom properties from the ones supplied as part of ZFS, use a colon (`:`) to create a custom namespace for the property.

```
# zfs set custom:costcenter=1234 tank
# zfs get custom:costcenter tank
NAME PROPERTY           VALUE SOURCE
tank custom:costcenter  1234  local
```

To remove a custom property, use `zfs inherit` with `-r`.
If the custom property is not defined in any of the parent datasets, this option removes it (but the pool's history still records the change).

```
# zfs inherit -r custom:costcenter tank
# zfs get custom:costcenter tank
NAME    PROPERTY           VALUE              SOURCE
tank    custom:costcenter  -                  -
# zfs get all tank | grep custom:costcenter
#
```

#### Getting and Setting Share Properties

Two commonly used and useful dataset properties are the NFS and SMB share options.
Setting these defines if and how ZFS shares datasets on the network.
On FreeBSD, ZFS integrates with the NFS server in the base system: setting the `sharenfs` property exports the dataset through man:mountd[8].
ZFS writes the export entry to [.filename]#/etc/zfs/exports#, which man:mountd[8] reads in addition to [.filename]#/etc/exports#.
Sharing datasets requires the NFS server enabled in [.filename]#/etc/rc.conf#:

[.programlisting]
```
zfs_enable="YES"
nfs_server_enable="YES"
```

The value of `sharenfs` is either `on`, `off`, or a list of man:exports[5] options to apply to the export.

To get the current status of a share, enter:

```
# zfs get sharenfs mypool/usr/home
NAME             PROPERTY  VALUE    SOURCE
mypool/usr/home  sharenfs  on       local
```

To enable sharing of a dataset, enter:

```
#  zfs set sharenfs=on mypool/usr/home
```

Set other options for sharing datasets through NFS, such as `-alldirs`, `-maproot` and `-network`.
To set options on a dataset shared through NFS, enter:

```
#  zfs set sharenfs="-alldirs,-maproot=root,-network=192.168.1.0/24" mypool/usr/home
```

The `sharesmb` property is not functional on FreeBSD, as the sharing library implements NFS only.
To serve a dataset over SMB, install a package such as package:net/samba422[] and export the path of the mounted dataset in its configuration.

### NFSv4 ACLs

ZFS on FreeBSD stores NFSv4-style ACLs natively; the `acltype` dataset property defaults to `nfsv4`.
Every file and directory can carry an access control list alongside the traditional permission bits, giving finer-grained control than the owner/group/other model.
Display and edit these lists with man:getfacl[1] and man:setfacl[1].

Display the ACL of a file:

```
% getfacl /usr/home/alice/notes.txt
# file: /usr/home/alice/notes.txt
# owner: alice
# group: alice
            owner@:rw-p--aARWcCos:-------:allow
            group@:r-----a-R-c--s:-------:allow
         everyone@:r-----a-R-c--s:-------:allow
```

Grant an additional user write access by adding an `allow` entry:

```
% setfacl -m u:bob:rwp::allow /usr/home/alice/notes.txt
```

Two dataset properties control how ACLs interact with traditional permission handling.
The `aclmode` property (`discard`, `groupmask`, `passthrough`, or `restricted`) governs what happens to the ACL when man:chmod[1] changes the permission bits of a file.
With the default, `discard`, chmod removes all ACL entries that do not represent the new file mode.
The `aclinherit` property (`discard`, `noallow`, `restricted`, `passthrough`, or `passthrough-x`) governs which ACL entries new files and directories inherit from their parent directory.
With the default, `restricted`, inherited entries lose the `write_acl` and `write_owner` permissions.

See man:setfacl[1] and man:zfsprops[7] for the full entry syntax and property descriptions.

### Managing Snapshots

crossref:zfs[zfs-term-snapshot,Snapshots] are one of the most powerful features of ZFS.
A snapshot provides a read-only, point-in-time copy of the dataset.
With Copy-On-Write (COW), ZFS creates snapshots fast by preserving older versions of the data on disk.
If no snapshots exist, ZFS reclaims space for future use when data is rewritten or deleted.
Snapshots preserve disk space by recording just the differences between the current dataset and a previous version.
Allowing snapshots on whole datasets, not on individual files or directories.
A snapshot from a dataset duplicates everything contained in it.
This includes the file system properties, files, directories, permissions, and so on.
Snapshots use no extra space when first created, but consume space as the blocks they reference change.
Recursive snapshots taken with `-r` create snapshots with the same name on the dataset and its children, providing a consistent moment-in-time snapshot of the file systems.
This can be important when an application has files on related datasets or that depend upon each other.
Without snapshots, a backup would have copies of the files from different points in time.

Snapshots in ZFS provide a variety of features that even other file systems with snapshot functionality lack.
A typical example of snapshot use is as a quick way of backing up the current state of the file system when performing a risky action like a software installation or a system upgrade.
If the action fails, rolling back to the snapshot returns the system to the same state when creating the snapshot.
If the upgrade was successful, delete the snapshot to free up space.
Without snapshots, a failed upgrade often requires restoring backups, which is tedious, time consuming, and may require downtime during which the system is unusable.
Rolling back to snapshots is fast, even while the system is running in normal operation, with little or no downtime.
The time savings are enormous with multi-terabyte storage systems considering the time required to copy the data from backup.
Snapshots are not a replacement for a complete backup of a pool, but offer a quick and easy way to store a dataset copy at a specific time.

#### Creating Snapshots

To create snapshots, use `zfs snapshot _dataset_@_snapshotname_`.
Adding `-r` creates a snapshot recursively, with the same name on all child datasets.

Create a recursive snapshot of the entire pool:

```
# zfs list -t all
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool                                 780M  93.2G   144K  none
mypool/ROOT                            777M  93.2G   144K  none
mypool/ROOT/default                    777M  93.2G   777M  /
mypool/tmp                             176K  93.2G   176K  /tmp
mypool/usr                             616K  93.2G   144K  /usr
mypool/usr/home                        184K  93.2G   184K  /usr/home
mypool/usr/ports                       144K  93.2G   144K  /usr/ports
mypool/usr/src                         144K  93.2G   144K  /usr/src
mypool/var                            1.29M  93.2G   616K  /var
mypool/var/crash                       148K  93.2G   148K  /var/crash
mypool/var/log                         178K  93.2G   178K  /var/log
mypool/var/mail                        144K  93.2G   144K  /var/mail
mypool/var/newname                    87.5K  93.2G  87.5K  /var/newname
mypool/var/newname@new_snapshot_name      0      -  87.5K  -
mypool/var/tmp                         152K  93.2G   152K  /var/tmp
# zfs snapshot -r mypool@my_recursive_snapshot
# zfs list -t snapshot
NAME                                        USED  AVAIL  REFER  MOUNTPOINT
mypool@my_recursive_snapshot                   0      -   144K  -
mypool/ROOT@my_recursive_snapshot              0      -   144K  -
mypool/ROOT/default@my_recursive_snapshot      0      -   777M  -
mypool/tmp@my_recursive_snapshot               0      -   176K  -
mypool/usr@my_recursive_snapshot               0      -   144K  -
mypool/usr/home@my_recursive_snapshot          0      -   184K  -
mypool/usr/ports@my_recursive_snapshot         0      -   144K  -
mypool/usr/src@my_recursive_snapshot           0      -   144K  -
mypool/var@my_recursive_snapshot               0      -   616K  -
mypool/var/crash@my_recursive_snapshot         0      -   148K  -
mypool/var/log@my_recursive_snapshot           0      -   178K  -
mypool/var/mail@my_recursive_snapshot          0      -   144K  -
mypool/var/newname@new_snapshot_name           0      -  87.5K  -
mypool/var/newname@my_recursive_snapshot       0      -  87.5K  -
mypool/var/tmp@my_recursive_snapshot           0      -   152K  -
```

Snapshots are not shown by a normal `zfs list` operation.
To list snapshots, append `-t snapshot` to `zfs list`.
`-t all` displays both file systems and snapshots.

Snapshots are not mounted directly, showing no path in the `MOUNTPOINT` column.
ZFS does not mention available disk space in the `AVAIL` column, as snapshots are read-only after their creation.
Compare the snapshot to the original dataset:

```
# zfs list -rt all mypool/usr/home
NAME                                    USED  AVAIL  REFER  MOUNTPOINT
mypool/usr/home                         184K  93.2G   184K  /usr/home
mypool/usr/home@my_recursive_snapshot      0      -   184K  -
```

Displaying both the dataset and the snapshot together reveals how snapshots work in crossref:zfs[zfs-term-cow,COW] fashion.
They save the changes (_delta_) made and not the complete file system contents all over again.
This means that snapshots take little space when making changes.
Observe space usage even more by copying a file to the dataset, then creating a second snapshot:

```
# cp /etc/passwd /var/tmp
# zfs snapshot mypool/var/tmp@after_cp
# zfs list -rt all mypool/var/tmp
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool/var/tmp                         206K  93.2G   118K  /var/tmp
mypool/var/tmp@my_recursive_snapshot    88K      -   152K  -
mypool/var/tmp@after_cp                   0      -   118K  -
```

The second snapshot contains the changes to the dataset after the copy operation.
This yields enormous space savings.
Notice that the size of the snapshot `_mypool/var/tmp@my_recursive_snapshot_` also changed in the `USED` column to show the changes between itself and the snapshot taken afterwards.

#### Comparing Snapshots

ZFS provides a built-in command to compare the differences in content between two snapshots.
This is helpful with a lot of snapshots taken over time when the user wants to see how the file system has changed over time.
For example, `zfs diff` lets a user find the latest snapshot that still contains a file deleted by accident.
Doing this for the two snapshots created in the previous section yields this output:

```
# zfs list -rt all mypool/var/tmp
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool/var/tmp                         206K  93.2G   118K  /var/tmp
mypool/var/tmp@my_recursive_snapshot    88K      -   152K  -
mypool/var/tmp@after_cp                   0      -   118K  -
# zfs diff mypool/var/tmp@my_recursive_snapshot
M       /var/tmp/
+       /var/tmp/passwd
```

The command lists the changes between the specified snapshot (in this case `_mypool/var/tmp@my_recursive_snapshot_`) and the live file system.
The first column shows the change type:

[.informaltable]
[cols="20%,80%"]
|===

|+
|Adding the path or file.

|-
|Deleting the path or file.

|M
|Modifying the path or file.

|R
|Renaming the path or file.
|===

Comparing the output with the table, it becomes clear that ZFS added [.filename]#passwd# after creating the snapshot `_mypool/var/tmp@my_recursive_snapshot_`.
This also resulted in a modification to the parent directory mounted at `_/var/tmp_`.

Comparing two snapshots is helpful when using the ZFS replication feature to transfer a dataset to a different host for backup purposes.

Compare two snapshots by providing the full dataset name and snapshot name of both datasets:

```
# cp /var/tmp/passwd /var/tmp/passwd.copy
# zfs snapshot mypool/var/tmp@diff_snapshot
# zfs diff mypool/var/tmp@my_recursive_snapshot mypool/var/tmp@diff_snapshot
M       /var/tmp/
+       /var/tmp/passwd
+       /var/tmp/passwd.copy
# zfs diff mypool/var/tmp@my_recursive_snapshot mypool/var/tmp@after_cp
M       /var/tmp/
+       /var/tmp/passwd
```

A backup administrator can compare two snapshots received from the sending host and determine the actual changes in the dataset.
See the crossref:zfs[zfs-zfs-send,Replication] section for more information.

#### Snapshot Rollback

When at least one snapshot is available, roll back to it at any time.
Most often this is the case when the current state of the dataset is no longer valid or an older version is preferred.
Scenarios such as local development tests gone wrong, botched system updates hampering the system functionality, or the need to restore deleted files or directories are all too common occurrences.
To roll back a snapshot, use `zfs rollback _snapshotname_`.
If a lot of changes are present, the operation will take a long time.
During that time, the dataset always remains in a consistent state, much like a database that conforms to ACID principles is performing a rollback.
This is happening while the dataset is live and accessible without requiring a downtime.
Once the snapshot rolled back, the dataset has the same state as it had when the snapshot was originally taken.
Rolling back to a snapshot discards all other data in that dataset not part of the snapshot.
Taking a snapshot of the current state of the dataset before rolling back to a previous one is a good idea when requiring some data later.
This way, the user can roll back and forth between snapshots without losing data that is still valuable.

In the first example, roll back a snapshot because a careless `rm` operation removed more data than intended.

```
# zfs list -rt all mypool/var/tmp
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool/var/tmp                         262K  93.2G   120K  /var/tmp
mypool/var/tmp@my_recursive_snapshot    88K      -   152K  -
mypool/var/tmp@after_cp               53.5K      -   118K  -
mypool/var/tmp@diff_snapshot              0      -   120K  -
# ls /var/tmp
passwd          passwd.copy     vi.recover
# rm /var/tmp/passwd*
# ls /var/tmp
vi.recover
```

At this point, the user notices the removal of extra files and wants them back.
ZFS provides an easy way to get them back using rollbacks, when performing snapshots of important data on a regular basis.
To get the files back and start over from the last snapshot, issue the command:

```
# zfs rollback mypool/var/tmp@diff_snapshot
# ls /var/tmp
passwd          passwd.copy     vi.recover
```

The rollback operation restored the dataset to the state of the last snapshot.
Rolling back to a snapshot taken much earlier with other snapshots taken afterwards is also possible.
When trying to do this, ZFS will issue this warning:

```
# zfs list -rt snapshot mypool/var/tmp
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool/var/tmp@my_recursive_snapshot    88K      -   152K  -
mypool/var/tmp@after_cp               53.5K      -   118K  -
mypool/var/tmp@diff_snapshot              0      -   120K  -
# zfs rollback mypool/var/tmp@my_recursive_snapshot
cannot rollback to 'mypool/var/tmp@my_recursive_snapshot': more recent snapshots exist
use '-r' to force deletion of the following snapshots:
mypool/var/tmp@after_cp
mypool/var/tmp@diff_snapshot
```

This warning means that snapshots exist between the current state of the dataset and the snapshot to which the user wants to roll back.
To complete the rollback delete these snapshots.
ZFS cannot track all the changes between different states of the dataset, because snapshots are read-only.
ZFS will not delete the affected snapshots unless the user specifies `-r` to confirm that this is the desired action.
If that is the intention, and understanding the consequences of losing all intermediate snapshots, issue the command:

```
# zfs rollback -r mypool/var/tmp@my_recursive_snapshot
# zfs list -rt snapshot mypool/var/tmp
NAME                                   USED  AVAIL  REFER  MOUNTPOINT
mypool/var/tmp@my_recursive_snapshot     8K      -   152K  -
# ls /var/tmp
vi.recover
```

The output from `zfs list -t snapshot` confirms the removal of the intermediate snapshots as a result of `zfs rollback -r`.

#### Restoring Individual Files from Snapshots

Snapshots live in a hidden directory under the parent dataset: [.filename]#.zfs/snapshot/snapshotname#.
By default, these directories will not show even when executing a standard `ls -a` .
Although the directory doesn't show, access it like any normal directory.
The property named `snapdir` controls whether these hidden directories show up in a directory listing.
Setting the property to `visible` allows them to appear in the output of `ls` and other commands that deal with directory contents.

```
# zfs get snapdir mypool/var/tmp
NAME            PROPERTY  VALUE    SOURCE
mypool/var/tmp  snapdir   hidden   default
# ls -a /var/tmp
.               ..              passwd          vi.recover
# zfs set snapdir=visible mypool/var/tmp
# ls -a /var/tmp
.               ..              .zfs            passwd          vi.recover
```

Restore individual files to a previous state by copying them from the snapshot back to the parent dataset.
The directory structure below [.filename]#.zfs/snapshot# has a directory named like the snapshots taken earlier to make it easier to identify them.
The next example shows how to restore a file from the hidden [.filename]#.zfs# directory by copying it from the snapshot containing the latest version of the file:

```
# rm /var/tmp/passwd
# ls -a /var/tmp
.               ..              .zfs            vi.recover
# ls /var/tmp/.zfs/snapshot
after_cp                my_recursive_snapshot
# ls /var/tmp/.zfs/snapshot/after_cp
passwd          vi.recover
# cp /var/tmp/.zfs/snapshot/after_cp/passwd /var/tmp
```

Even if the `snapdir` property is set to hidden, running `ls .zfs/snapshot` will still list the contents of that directory.
The administrator decides whether to display these directories.
This is a per-dataset setting.
Copying files or directories from this hidden [.filename]#.zfs/snapshot# is simple enough.
Trying it the other way around results in this error:

```
# cp /etc/rc.conf /var/tmp/.zfs/snapshot/after_cp/
cp: /var/tmp/.zfs/snapshot/after_cp/rc.conf: Read-only file system
```

The error reminds the user that snapshots are read-only and cannot change after creation.
Copying files into and removing them from snapshot directories are both disallowed because that would change the state of the dataset they represent.

Snapshots consume space based on how much the parent file system has changed since the time of the snapshot.
The `used` property of a snapshot tracks the space the snapshot uses; its `written` property shows how much data was written between the previous snapshot and this one.

To destroy snapshots and reclaim the space, use `zfs destroy _dataset_@_snapshot_`.
Adding `-r` recursively removes all snapshots with the same name under the parent dataset.
Adding `-n -v` to the command displays a list of the snapshots to be deleted and an estimate of the space it would reclaim without performing the actual destroy operation.

#### Snapshot Holds

A crossref:zfs[zfs-term-hold,hold] places a user-defined tag on a snapshot and prevents its destruction.
Attempts to destroy a held snapshot with `zfs destroy` fail with `EBUSY`.
A snapshot can carry any number of holds, each identified by a unique tag name.
Holds protect snapshots that other processes still depend on, such as the most recent snapshot shared by both sides of a replication chain (see crossref:zfs[zfs-zfs-send,Replication]).
Destroying that common snapshot by accident forces the next replication to start over with a full stream.

Place a hold with `zfs hold _tag_ _snapshot_`.
Adding `-r` also holds the snapshots with the same name on all child datasets.

```
# zfs hold keepme mypool/var/tmp@my_recursive_snapshot
# zfs destroy mypool/var/tmp@my_recursive_snapshot
cannot destroy snapshot mypool/var/tmp@my_recursive_snapshot: dataset is busy
```

`zfs holds` lists the holds on a snapshot, showing the tag name and the time of placing each hold:

```
# zfs holds mypool/var/tmp@my_recursive_snapshot
NAME                                  TAG     TIMESTAMP
mypool/var/tmp@my_recursive_snapshot  keepme  Sat Jul 11 09:41 2026
```

Remove a hold with `zfs release`.
Destroying the snapshot becomes possible again once the last hold on it is released:

```
# zfs release keepme mypool/var/tmp@my_recursive_snapshot
# zfs destroy mypool/var/tmp@my_recursive_snapshot
```

See man:zfs-hold[8] for more information.

### Bookmarks

A crossref:zfs[zfs-term-bookmark,bookmark] records the point in time at which a snapshot was created, without keeping any of the snapshot data.
Bookmarks consume almost no space, no matter how much the dataset changes afterwards.
Like a snapshot, a bookmark can serve as the source of an incremental `zfs send`.
Unlike a snapshot, it does not prevent ZFS from freeing the old data.
This combination makes bookmarks useful for incremental replication: after sending a snapshot to another pool, bookmark it and destroy it on the sending side, reclaiming the space while the receiving side keeps its copy of the snapshot.
See crossref:zfs[zfs-send-incremental,Incremental Backups] for the replication workflow itself.

Create a bookmark from a snapshot with `zfs bookmark`.
Bookmark names use `#` as the separator between the dataset name and the bookmark name, in the same way snapshot names use `@`.

```
# zfs snapshot mypool/data@snap1
# zfs send mypool/data@snap1 | zfs receive backup/data
# zfs bookmark mypool/data@snap1 mypool/data#snap1bm
# zfs destroy mypool/data@snap1
```

List bookmarks with `zfs list -t bookmark`:

```
# zfs list -t bookmark mypool/data
NAME                 USED  AVAIL  REFER  MOUNTPOINT
mypool/data#snap1bm     -      -   184K  -
```

When the time comes for the next incremental backup, take a new snapshot and use the bookmark as the incremental source:

```
# zfs snapshot mypool/data@snap2
# zfs send -i mypool/data#snap1bm mypool/data@snap2 | zfs receive backup/data
```

This works because the receiving pool still has the snapshot _backup/data@snap1_ matching the bookmark.
Bookmarks serve as incremental sources only.
Mounting a bookmark, rolling back to it, or restoring files from it is impossible, as it contains no data.
See man:zfs-bookmark[8] for more information.

### Managing Clones

A clone is a copy of a snapshot treated more like a regular dataset.
Unlike a snapshot, a clone is writeable and mountable, and has its own properties.
After creating a clone using `zfs clone`, destroying the originating snapshot is impossible.
To reverse the child/parent relationship between the clone and the snapshot use `zfs promote`.
Promoting a clone makes the snapshot become a child of the clone, rather than of the original parent dataset.
This will change how ZFS accounts for the space, but not actually change the amount of space consumed.
Mounting the clone anywhere within the ZFS file system hierarchy is possible, not only below the original location of the snapshot.

To show the clone feature use this example dataset:

```
# zfs list -rt all camino/home/joe
NAME                    USED  AVAIL  REFER  MOUNTPOINT
camino/home/joe         108K   1.3G    87K  /usr/home/joe
camino/home/joe@plans    21K      -  85.5K  -
camino/home/joe@backup    0K      -    87K  -
```

A typical use for clones is to experiment with a specific dataset while keeping the snapshot around to fall back to in case something goes wrong.
Since snapshots cannot change, create a read/write clone of a snapshot.
After achieving the desired result in the clone, promote the clone to a dataset and remove the old file system.
Removing the parent dataset is not strictly necessary, as the clone and dataset can coexist without problems.

```
# zfs clone camino/home/joe@backup camino/home/joenew
# ls /usr/home/joe*
/usr/home/joe:
backup.txz     plans.txt

/usr/home/joenew:
backup.txz     plans.txt
# df -h /usr/home
Filesystem          Size    Used   Avail Capacity  Mounted on
usr/home/joe        1.3G     31k    1.3G     0%    /usr/home/joe
usr/home/joenew     1.3G     31k    1.3G     0%    /usr/home/joenew
```

Creating a clone makes it an exact copy of the state the dataset was in when taking the snapshot.
Changing the clone independently from its originating dataset is possible now.
The connection between the two is the snapshot.
ZFS records this connection in the property `origin`.
Promoting the clone with `zfs promote` makes the clone an independent dataset.
This removes the value of the `origin` property and disconnects the newly independent dataset from the snapshot.
This example shows it:

```
# zfs get origin camino/home/joenew
NAME                  PROPERTY  VALUE                     SOURCE
camino/home/joenew    origin    camino/home/joe@backup    -
# zfs promote camino/home/joenew
# zfs get origin camino/home/joenew
NAME                  PROPERTY  VALUE   SOURCE
camino/home/joenew    origin    -       -
```

After making some changes like copying [.filename]#loader.conf# to the promoted clone, for example, the old directory becomes obsolete in this case.
Instead, the promoted clone can replace it.
To do this, `zfs destroy` the old dataset first and then `zfs rename` the clone to the old dataset name (or to an entirely different name).

```
# cp /boot/defaults/loader.conf /usr/home/joenew
# zfs destroy -f camino/home/joe
# zfs rename camino/home/joenew camino/home/joe
# ls /usr/home/joe
backup.txz     loader.conf     plans.txt
# df -h /usr/home
Filesystem          Size    Used   Avail Capacity  Mounted on
usr/home/joe        1.3G    128k    1.3G     0%    /usr/home/joe
```

The cloned snapshot is now an ordinary dataset.
It contains all the data from the original snapshot plus the files added to it like [.filename]#loader.conf#.
Clones provide useful features to ZFS users in different scenarios.
For example, provide jails as snapshots containing different sets of installed applications.
Users can clone these snapshots and add their own applications as they see fit.
Once satisfied with the changes, promote the clones to full datasets and provide them to end users to work with like they would with a real dataset.
This saves time and administrative overhead when providing these jails.

### Block Cloning

crossref:zfs[zfs-term-block-cloning,Block cloning] brings copy-on-write to individual file copies.
When enabled, copying a file with man:cp[1] does not duplicate the file data.
Instead, the new file refers to the same blocks as the original, and ZFS writes new blocks only when either file changes afterwards.
man:cp[1] performs copies with man:copy_file_range[2], which ZFS turns into block clone operations, making copies within a pool almost instantaneous and consuming no additional space at first.

Unlike crossref:zfs[zfs-zfs-deduplication,deduplication], block cloning keeps no memory-hungry table of checksums.
Sharing happens at the moment of the copy only, and writing identical data in separate operations still stores it twice.
Unlike crossref:zfs[zfs-zfs-clones,clones], block cloning requires no snapshot, works on individual files rather than whole datasets, and leaves no `origin` relationship behind.

Block cloning requires the `block_cloning` pool feature from OpenZFS 2.2, first shipped in FreeBSD 14.0 (see man:zpool-features[7]).
The man:sysctl[8] `vfs.zfs.bclone_enabled` controls whether ZFS actually creates block clones.
It defaults to 0 on FreeBSD 14.x and to 1 on FreeBSD 15.0.
While the sysctl is 0, `copy_file_range()` falls back to an ordinary copy.
To enable block cloning on FreeBSD 14.x:

```
# sysctl vfs.zfs.bclone_enabled=1
vfs.zfs.bclone_enabled: 0 -> 1
```

To keep the setting across reboots, add this line to [.filename]#/etc/sysctl.conf#:

[.programlisting]
```
vfs.zfs.bclone_enabled=1
```

The pool properties `bcloneused`, `bclonesaved`, and `bcloneratio` show the space used by cloned blocks, the space saved by cloning, and the resulting savings ratio:

```
# cp /var/tmp/database.dump /var/tmp/database.copy
# zpool list -o name,bcloneused,bclonesaved,bcloneratio mypool
NAME    BCLONE_USED  BCLONE_SAVED  BCLONE_RATIO
mypool         1.7G          1.7G         2.00x
```

### Replication

Keeping data on a single pool in one location exposes it to risks like theft and natural or human disasters.
Making regular backups of the entire pool is vital.
ZFS provides a built-in serialization feature that can send a stream representation of the data to standard output.
Using this feature, storing this data on another pool connected to the local system is possible, as is sending it over a network to another system.
Snapshots are the basis for this replication (see the section on
crossref:zfs[zfs-zfs-snapshot,ZFS snapshots]).
The commands used for replicating data are `zfs send` and `zfs receive`.

These examples show ZFS replication with these two pools:

```
# zpool list
NAME    SIZE  ALLOC   FREE   CKPOINT  EXPANDSZ   FRAG   CAP  DEDUP  HEALTH  ALTROOT
backup  960M    77K   896M         -         -     0%    0%  1.00x  ONLINE  -
mypool  984M  43.7M   940M         -         -     0%    4%  1.00x  ONLINE  -
```

The pool named _mypool_ is the primary pool where writing and reading data happens on a regular basis.
Using a second standby pool _backup_ in case the primary pool becomes unavailable.
Note that this fail-over is not done automatically by ZFS, but must be manually done by a system administrator when needed.
Use a snapshot to provide a consistent file system version to replicate.
After creating a snapshot of _mypool_, copy it to the _backup_ pool by replicating snapshots.
This does not include changes made since the most recent snapshot.

```
# zfs snapshot mypool@backup1
# zfs list -t snapshot
NAME                    USED  AVAIL  REFER  MOUNTPOINT
mypool@backup1             0      -  43.6M  -
```

Now that a snapshot exists, use `zfs send` to create a stream representing the contents of the snapshot.
Store this stream as a file or receive it on another pool.
Write the stream to standard output, but redirect to a file or pipe or an error appears:

```
# zfs send mypool@backup1
Error: Stream can not be written to a terminal.
You must redirect standard output.
```

To back up a dataset with `zfs send`, redirect to a file located on the mounted backup pool.
Ensure that the pool has enough free space to accommodate the size of the sent snapshot, which means the data contained in the snapshot, not the changes from the previous snapshot.

```
# zfs send mypool@backup1 > /backup/backup1
# zpool list
NAME    SIZE  ALLOC   FREE   CKPOINT  EXPANDSZ   FRAG    CAP  DEDUP  HEALTH  ALTROOT
backup  960M  63.7M   896M         -         -     0%     6%  1.00x  ONLINE  -
mypool  984M  43.7M   940M         -         -     0%     4%  1.00x  ONLINE  -
```

The `zfs send` transferred all the data in the snapshot called _backup1_ to the pool named _backup_.
To create and send these snapshots automatically, use a man:cron[8] job.

Instead of storing the backups as archive files, ZFS can receive them as a live file system, allowing direct access to the backed up data.
To get to the actual data contained in those streams, use `zfs receive` to transform the streams back into files and directories.
The example below combines `zfs send` and `zfs receive` using a pipe to copy the data from one pool to another.
Use the data directly on the receiving pool after the transfer is complete.
It is only possible to replicate a dataset to an empty dataset.

```
# zfs snapshot mypool@replica1
# zfs send -v mypool@replica1 | zfs receive backup/mypool
full send of mypool@replica1 estimated size is 50.1M
total estimated size is 50.1M
TIME        SENT   SNAPSHOT mypool@replica1
10:22:01   9.75M   mypool@replica1
10:22:02   25.4M   mypool@replica1

# zpool list
NAME    SIZE  ALLOC   FREE   CKPOINT  EXPANDSZ   FRAG    CAP  DEDUP  HEALTH  ALTROOT
backup  960M  63.7M   896M         -         -     0%     6%  1.00x  ONLINE  -
mypool  984M  43.7M   940M         -         -     0%     4%  1.00x  ONLINE  -
```

#### Incremental Backups

`zfs send` can also determine the difference between two snapshots and send individual differences between the two.
This saves disk space and transfer time.
For example:

```
# zfs snapshot mypool@replica2
# zfs list -t snapshot
NAME                    USED  AVAIL  REFER  MOUNTPOINT
mypool@replica1         5.72M      -  43.6M  -
mypool@replica2             0      -  44.1M  -
# zpool list
NAME    SIZE  ALLOC   FREE   CKPOINT  EXPANDSZ   FRAG   CAP  DEDUP  HEALTH  ALTROOT
backup  960M  61.7M   898M         -         -     0%    6%  1.00x  ONLINE  -
mypool  960M  50.2M   910M         -         -     0%    5%  1.00x  ONLINE  -
```

Create a second snapshot called _replica2_.
This second snapshot contains changes made to the file system between now and the previous snapshot, _replica1_.
Using `zfs send -i` and indicating the pair of snapshots generates an incremental replica stream containing the changed data.
This succeeds if the initial snapshot already exists on the receiving side.

```
# zfs send -v -i mypool@replica1 mypool@replica2 | zfs receive backup/mypool
send from @replica1 to mypool@replica2 estimated size is 5.02M
total estimated size is 5.02M
TIME        SENT   SNAPSHOT mypool@replica2

# zpool list
NAME    SIZE  ALLOC   FREE   CKPOINT  EXPANDSZ   FRAG  CAP  DEDUP  HEALTH  ALTROOT
backup  960M  80.8M   879M         -         -     0%   8%  1.00x  ONLINE  -
mypool  960M  50.2M   910M         -         -     0%   5%  1.00x  ONLINE  -

# zfs list
NAME                         USED  AVAIL  REFER  MOUNTPOINT
backup                      55.4M   240G   152K  /backup
backup/mypool               55.3M   240G  55.2M  /backup/mypool
mypool                      55.6M  11.6G  55.0M  /mypool

# zfs list -t snapshot
NAME                                         USED  AVAIL  REFER  MOUNTPOINT
backup/mypool@replica1                       104K      -  50.2M  -
backup/mypool@replica2                          0      -  55.2M  -
mypool@replica1                             29.9K      -  50.0M  -
mypool@replica2                                 0      -  55.0M  -
```

The incremental stream replicated the changed data rather than the entirety of _replica1_.
Sending the differences alone took much less time to transfer and saved disk space by not copying the whole pool each time.
This is useful when replicating over a slow network or one charging per transferred byte.

A new file system, _backup/mypool_, is available with the files and data from the pool _mypool_.
Specifying `-p` copies the dataset properties including compression settings, quotas, and mount points.
Specifying `-R` copies all child datasets of the dataset along with their properties.
Automate sending and receiving to create regular backups on the second pool.
The crossref:zfs[zfs-send-options,Send Stream Options] section describes these and other useful options in more detail.

#### Send Stream Options

`zfs send` provides options that control what a stream includes and how compact it is.
Specifying `-p` includes the dataset properties, such as compression settings, quotas, and mount points, in the stream.
Specifying `-R` generates a replication stream package, which includes the dataset, all child datasets, snapshots, clones, and properties up to the named snapshot, and implies `-p`.
The example in crossref:zfs[zfs-send-ssh,Sending Encrypted Backups over SSH] uses `-R` to replicate a complete dataset tree.
Specifying `-v` prints information about the generated stream, including a per-second progress report.

Other options change the format of the data blocks in the stream:

* `-L` permits blocks larger than 128 KB in the stream, preserving the on-disk block size of datasets with a `recordsize` above 128 KB instead of splitting those blocks.
* `-e` generates a more compact stream by using `WRITE_EMBEDDED` records for tiny blocks that the `embedded_data` pool feature stores directly in the block pointer.
* `-c` sends blocks that are compressed on disk in their compressed form rather than decompressing them first, saving CPU time on both systems and reducing the amount of data transferred for compressed datasets.
* `-w` sends an encrypted dataset in raw form, exactly as stored on disk and without loading its encryption key, as described in crossref:zfs[zfs-encrypted-send,Sending Encrypted Datasets]. For unencrypted datasets, `-w` is equivalent to `-Lec`.

Combining these options as `zfs send -Lec` is a good default on modern pools.
The receiving pool must support every feature the stream uses, and `zfs receive` rejects a stream that requires a feature the pool lacks.
See man:zfs-send[8] and man:zpool-features[7] for the full list of options and the pool features they depend on.

#### Resumable Transfers

A dropped network connection or a reboot during a large transfer normally means starting over from the beginning.
Using `zfs receive -s` keeps the partially received state on the receiving dataset instead of deleting it when the stream ends prematurely.

```
# zfs send -v mypool@replica1 | zfs receive -s backup/mypool
full send of mypool@replica1 estimated size is 50.1M
total estimated size is 50.1M
TIME        SENT   SNAPSHOT mypool@replica1
10:31:01   9.75M   mypool@replica1
^C
```

After the interruption, the receiving dataset stores an opaque resume token in its `receive_resume_token` property.
The token records which snapshot the interrupted stream contained and how much of it arrived.
Passing the token to `zfs send -t` generates a new stream that continues where the transfer stopped:

```
# zfs get -H -o value receive_resume_token backup/mypool
1-1211c4f4a-f8-789c636064000310a501c49c50360710a715e5e7a69766a63040c1eabb735735ce8f8d5420c0e5c9e8d4d3d28a5388e4d3d200
# zfs send -t $(zfs get -H -o value receive_resume_token backup/mypool) | zfs receive -s backup/mypool
```

The resumed transfer completes normally and removes the saved partial state.
Until resumed or aborted, the partial state consumes space on the receiving pool and blocks other receives into the same dataset.
To abandon an interrupted transfer instead of resuming it, use `zfs receive -A` to delete the saved partial state:

```
# zfs receive -A backup/mypool
```

#### Sending Encrypted Backups over SSH

Sending streams over the network is a good way to keep a remote backup, but it does come with a drawback.
Data sent over the network link is not encrypted, allowing anyone to intercept and transform the streams back into data without the knowledge of the sending user.
This is undesirable when sending the streams over the internet to a remote host.
Use SSH to securely encrypt data sent over a network connection.
Since ZFS requires redirecting the stream from standard output, piping it through SSH is easy.
To keep the contents of the file system encrypted on the remote system as well, use crossref:zfs[zfs-native-encryption,native encryption] and send the dataset as a raw stream, as described in crossref:zfs[zfs-encrypted-send,Sending Encrypted Datasets].

Change some settings and take security precautions first.
This describes the necessary steps required for the `zfs send` operation;  for more information on SSH, see crossref:security[openssh,"OpenSSH"].

Change the configuration as follows:

* Passwordless SSH access between sending and receiving host using SSH keys
* ZFS requires the privileges of the `root` user to send and receive streams. This requires logging in to the receiving system as `root`.
* Security reasons prevent `root` from logging in by default.
* Use the crossref:zfs[zfs-zfs-allow,ZFS Delegation] system to allow a non-`root` user on each system to perform the respective send and receive operations.
On the sending system:

```
# zfs allow -u someuser send,snapshot mypool
```

* To mount the pool, the unprivileged user must own the directory, and regular users need permission to mount file systems.

On the receiving system:

```
# sysctl vfs.usermount=1
vfs.usermount: 0 -> 1
# echo vfs.usermount=1 >> /etc/sysctl.conf
# zfs create recvpool/backup
# zfs allow -u someuser create,mount,receive recvpool/backup
# chown someuser /recvpool/backup
```

The unprivileged user can receive and mount datasets now, and replicates the _home_ dataset to the remote system:

```
% zfs snapshot -r mypool/home@monday
% zfs send -R mypool/home@monday | ssh someuser@backuphost zfs recv -dvu recvpool/backup
```

Create a recursive snapshot called _monday_ of the file system dataset _home_ on the pool _mypool_.
Then `zfs send -R` includes the dataset, all child datasets, snapshots, clones, and settings in the stream.
Pipe the output through SSH to the waiting `zfs receive` on the remote host _backuphost_.
Using an IP address or fully qualified domain name is good practice.
The receiving machine writes the data to the _backup_ dataset on the _recvpool_ pool.
Adding `-d` to `zfs recv` discards the first element of the sent snapshot's path, usually the pool name, and grafts the remaining path onto the receiving dataset, creating any required intermediate file systems.
`-u` causes the file systems to not mount on the receiving side.
Using `-v` shows more details about the transfer, including the elapsed time and the amount of data transferred.

#### Corrective Receive

A scrub detects corrupted data, but on a pool without enough redundancy it cannot repair the damage and reports permanent errors instead.
When an intact copy of the affected snapshot exists on another pool, a corrective receive with `zfs receive -c` heals the damaged blocks in place, using the send stream as a source of healthy data.
The dataset stays where it is, without any rollback or rename.

[NOTE]
====
Corrective receive requires OpenZFS 2.2, first shipped in FreeBSD 14.0.
====

In this example, a scrub of the single-disk pool _mypool_ found unrecoverable damage:

```
# zpool status -v mypool
  pool: mypool
 state: ONLINE
status: One or more devices has experienced an error resulting in data
        corruption.  Applications may be affected.
action: Restore the file in question if possible.  Otherwise restore the
        entire pool from backup.
   see: https://openzfs.github.io/openzfs-docs/msg/ZFS-8000-8A
  scan: scrub repaired 0B in 00:01:22 with 1 errors on Sat Jul 11 09:14:37 2026
config:

        NAME        STATE     READ WRITE CKSUM
        mypool      ONLINE       0     0     0
          ada0      ONLINE       0     0     2

errors: Permanent errors have been detected in the following files:

        /mypool/reports/summary-2026.db
```

The snapshot _replica2_ still references the damaged blocks, and the _backup_ pool holds an intact copy of that snapshot.
Send the snapshot from the backup pool and receive it correctively into the matching snapshot on the damaged pool, then scrub to confirm the repair:

```
# zfs send backup/mypool@replica2 | zfs receive -c mypool@replica2
# zpool scrub -w mypool
# zpool status mypool | grep errors:
errors: No known data errors
```

The stream must contain the same snapshot that exists on the damaged dataset.
Corrective receive heals only the data blocks present in the stream; it cannot repair metadata or data written after the snapshot was taken.
Always run a crossref:zfs[zfs-zpool-scrub,scrub] afterwards to verify that the pool no longer contains damaged data.

### Dataset, User, and Group Quotas

Use crossref:zfs[zfs-term-quota,Dataset quotas] to restrict the amount of space consumed by a particular dataset.
crossref:zfs[zfs-term-refquota,Reference Quotas] work in much the same way, but count the space used by the dataset itself, excluding snapshots and child datasets.
Similarly, use crossref:zfs[zfs-term-userquota,user] and crossref:zfs[zfs-term-groupquota,group] quotas to prevent users or groups from using up all the space in the pool or dataset.
Project quotas, described below, restrict the space consumed by an arbitrary directory tree instead.

The following examples assume that the users already exist in the system.
Before adding a user to the system, make sure to create their home dataset first and set the `mountpoint` to `/home/_bob_`.
Then, create the user and make the home directory point to the dataset's `mountpoint` location.
This will properly set owner and group permissions without shadowing any pre-existing home directory paths that might exist.

To enforce a dataset quota of 10 GB for [.filename]#storage/home/bob#:

```
# zfs set quota=10G storage/home/bob
```

To enforce a reference quota of 10 GB for [.filename]#storage/home/bob#:

```
# zfs set refquota=10G storage/home/bob
```

To remove a quota of 10 GB for [.filename]#storage/home/bob#:

```
# zfs set quota=none storage/home/bob
```

The general format is `userquota@_user_=_size_`, and the user's name must be in one of these formats:

* POSIX compatible name such as _joe_.
* POSIX numeric ID such as _789_.
* SID name such as _joe.bloggs@example.com_.
* SID numeric ID such as _S-1-123-456-789_.

For example, to enforce a user quota of 50 GB for the user named _joe_:

```
# zfs set userquota@joe=50G storage/home/joe
```

To remove any quota:

```
# zfs set userquota@joe=none storage/home/joe
```

[NOTE]
====
User quota properties are not displayed by `zfs get all`.
Non-`root` users can't see other's quotas unless granted the `userquota` privilege.
Users with this privilege are able to view and set everyone's quota.
====

The general format for setting a group quota is: `groupquota@_group_=_size_`.

To set the quota for the group _firstgroup_ to 50 GB, use:

```
# zfs set groupquota@firstgroup=50G storage/home
```

To remove the quota for the group _firstgroup_, or to make sure that one is not set, instead use:

```
# zfs set groupquota@firstgroup=none storage/home
```

As with the user quota property, non-`root` users can see the quotas associated with the groups to which they belong.
A user with the `groupquota` privilege or `root` can view and set all quotas for all groups.

To display the amount of space used by each user on a file system or snapshot along with any quotas, use `zfs userspace`.
For group information, use `zfs groupspace`.
For more information about supported options or how to display specific options alone, refer to man:zfs-userspace[8].

Privileged users and `root` can list the quota for [.filename]#storage/home/bob# using:

```
# zfs get quota storage/home/bob
```

#### Project Quotas

Dataset and user quotas do not fit every layout.
When several directory trees belonging to different projects share a single dataset, project quotas restrict the space consumed by each tree instead.
A project is an arbitrary numeric identifier tagged onto files and directories.

`zfs project` manages the project ID of files and directories.
Setting the project inherit flag on a directory makes new files and subdirectories created inside it inherit its project ID.
To assign project ID _42_ to an existing tree, set the flag and the ID recursively:

```
# zfs project -s -p 42 -r /storage/proj
```

Enforce a limit of 100 GB on all files belonging to project _42_ with the `projectquota` property:

```
# zfs set projectquota@42=100G storage
```

`zfs projectspace` displays the space consumed by each project on a dataset along with any quotas:

```
# zfs projectspace -o name,used,quota storage
NAME   USED  QUOTA
42    1.95G   100G
```

The `projectobjquota` property limits the number of objects a project may own in the same way.
Display or clear the project ID of a directory with `zfs project -d` and `zfs project -C`.
Refer to man:zfs-project[8] and man:zfsprops[7] for details.

### Reservations

crossref:zfs[zfs-term-reservation,Reservations] guarantee an always-available amount of space on a dataset.
The reserved space will not be available to any other dataset.
This useful feature ensures that free space is available for an important dataset or log files.

The general format of the `reservation` property is `reservation=_size_`, so to set a reservation of 10 GB on [.filename]#storage/home/bob#, use:

```
# zfs set reservation=10G storage/home/bob
```

To clear any reservation:

```
# zfs set reservation=none storage/home/bob
```

The same principle applies to the `refreservation` property for setting a crossref:zfs[zfs-term-refreservation,Reference Reservation], with the general format `refreservation=_size_`.

This command shows any reservations or refreservations that exist on [.filename]#storage/home/bob#:

```
# zfs get reservation storage/home/bob
# zfs get refreservation storage/home/bob
```

### Compression

ZFS provides transparent compression.
Compressing data written at the block level saves space and also increases disk throughput.
If data compresses by 25% the compressed data writes to the disk at the same rate as the uncompressed version, resulting in an effective write speed of 125%.
Compression can also be a great alternative to crossref:zfs[zfs-zfs-deduplication,Deduplication] because it does not require extra memory.

ZFS offers different compression algorithms, each with different trade-offs.
On OpenZFS 2.2 and later, newly created pools and datasets default to `compression=on`, which selects LZ4.
LZ4 compresses the entire pool without the large performance trade-off of other algorithms.
The biggest advantage to LZ4 is the _early abort_ feature.
If LZ4 does not achieve at least 12.5% compression in the header part of the data, ZFS writes the block uncompressed to avoid wasting CPU cycles trying to compress data that is either already compressed or uncompressible.
Changing the `compression` property affects new writes only; existing data keeps its old encoding until rewritten (see crossref:zfs[zfs-zfs-rewrite,Rewriting Existing Data]).
For details about the different compression algorithms available in ZFS, see the crossref:zfs[zfs-term-compression,Compression] entry in the terminology section.

The administrator can see the effectiveness of compression using dataset properties.

```
# zfs get used,compressratio,compression,logicalused mypool/compressed_dataset
NAME                       PROPERTY       VALUE  SOURCE
mypool/compressed_dataset  used           449G   -
mypool/compressed_dataset  compressratio  1.11x  -
mypool/compressed_dataset  compression    lz4    local
mypool/compressed_dataset  logicalused    496G   -
```

The dataset is using 449 GB of space (the used property).
Without compression, it would have taken 496 GB of space (the `logicalused` property).
This results in a 1.11:1 compression ratio.

Compression can have an unexpected side effect when combined with crossref:zfs[zfs-term-userquota,User Quotas].
User quotas restrict how much actual space a user consumes on a dataset _after compression_.
If a user has a quota of 10 GB, and writes 10 GB of compressible data, they will still be able to store more data.
If they later update a file, say a database, with more or less compressible data, the amount of space available to them will change.
This can result in the odd situation where a user did not increase the actual amount of data (the `logicalused` property), but the change in compression caused them to reach their quota limit.

Compression can have a similar unexpected interaction with backups.
Quotas are often used to limit data storage to ensure there is enough backup space available.
Since quotas do not consider compression ZFS may write more data than would fit with uncompressed backups.

### Zstandard Compression

OpenZFS 2.0 added the Zstandard (Zstd) compression algorithm.
Zstd offers higher compression ratios than the default LZ4 while offering much greater speeds than the alternative, gzip.

Zstd provides a large selection of compression levels, providing fine-grained control over performance versus compression ratio.
One of the main advantages of Zstd is that the decompression speed is independent of the compression level.
For data written once but read often, Zstd allows the use of the highest compression levels without a read performance penalty.

Even with frequent data updates, enabling compression often provides higher performance.
One of the biggest advantages comes from the compressed ARC feature.
ZFS's Adaptive Replacement Cache (ARC) caches the compressed version of the data in RAM, decompressing it each time.
This allows the same amount of RAM to store more data and metadata, increasing the cache hit ratio.

ZFS offers 19 levels of Zstd compression, each offering incrementally more space savings in exchange for slower compression.
The default level is `zstd-3` and offers greater compression than LZ4 without being much slower.
Levels above 10 require large amounts of memory to compress each block and systems with less than 16 GB of RAM should not use them.
ZFS uses a selection of the Zstd _fast_ levels also, which get correspondingly faster but support lower compression ratios.
ZFS supports `zstd-fast-1` through `zstd-fast-10`, `zstd-fast-20` through `zstd-fast-100` in increments of 10, and `zstd-fast-500` and `zstd-fast-1000` which provide minimal compression, but offer high performance.

If ZFS is not able to get the required memory to compress a block with Zstd, it will fall back to storing the block uncompressed.
This is unlikely to happen except at the highest levels of Zstd on memory constrained systems.
ZFS counts how often this has occurred since loading the ZFS module with `kstat.zfs.misc.zstd.compress_alloc_fail`.

### Rewriting Existing Data

[NOTE]
====
`zfs rewrite` requires OpenZFS 2.4, first shipped in FreeBSD 15.0.
====

Properties like `compression`, `checksum`, `dedup`, and `copies` affect newly written data only.
Changing them leaves existing blocks stored as they were, and applying the new values traditionally required a send/receive cycle or copying every file back and forth.
`zfs rewrite` instead rewrites the blocks of existing files in place, as if they were atomically read and written back, so the current property values take effect without those workarounds.

The command operates on files and directories rather than dataset names.
To apply a newly chosen compression algorithm to a whole dataset, recurse from its mount point:

```
# zfs set compression=zstd mypool/archive
# zfs rewrite -r /mypool/archive
```

Adding `-v` prints the name of every rewritten file.
`-x` keeps the recursion from crossing mount points into child datasets, and `-o` and `-l` restrict the rewrite to a byte range within a file.
Property changes that would alter the logical block size, such as `recordsize`, have no effect on rewritten files.

Rewritten blocks are new blocks: snapshots taken before the rewrite keep referencing the old copies, so space usage can grow until those snapshots are destroyed.
`zfs rewrite` does not work through snapshots for the same reason.
Refer to man:zfs-rewrite[8] for details.

### Deduplication

When enabled, crossref:zfs[zfs-term-deduplication,deduplication] uses the checksum of each block to detect duplicate blocks.
When a new block is a duplicate of an existing block, ZFS writes a new reference to the existing data instead of the whole duplicate block.
Tremendous space savings are possible if the data contains a lot of duplicated files or repeated information.
Warning: deduplication requires a large amount of memory, and enabling compression instead provides most of the space savings without the extra cost.

`dedup` is a dataset property, not a pool property.
To activate deduplication, set it on a dataset:

```
# zfs set dedup=on pool
```

This example sets the property on the root dataset of the pool _pool_, so every dataset in the pool inherits it.
Limiting deduplication to the datasets that actually store duplicate-heavy data keeps the deduplication table smaller.

Deduplicating only affects new data written to the dataset.
Merely activating this option will not deduplicate data already written.
On FreeBSD 15.0, crossref:zfs[zfs-zfs-rewrite,`zfs rewrite`] can rewrite existing data so that it passes through deduplication.
A pool with a freshly activated deduplication property will look like this example:

```
# zpool list
NAME  SIZE ALLOC  FREE   CKPOINT  EXPANDSZ   FRAG   CAP   DEDUP   HEALTH   ALTROOT
pool 2.84G 2.19M 2.83G         -         -     0%    0%   1.00x   ONLINE   -
```

The `DEDUP` column shows the actual rate of deduplication for the pool.
A value of `1.00x` shows that data has not deduplicated yet.
The next example copies some system binaries three times into different directories on the deduplicated pool created above.

```
# for d in dir1 dir2 dir3; do
> mkdir $d && cp -R /usr/bin $d &
> done
```

To observe deduplicating of redundant data, use:

```
# zpool list
NAME SIZE  ALLOC  FREE   CKPOINT  EXPANDSZ   FRAG  CAP   DEDUP   HEALTH   ALTROOT
pool 2.84G 20.9M 2.82G         -         -     0%   0%   3.00x   ONLINE   -
```

The `DEDUP` column shows a factor of `3.00x`.
Detecting and deduplicating copies of the data uses a third of the space.
The potential for space savings can be enormous, but comes at the cost of having enough memory to keep track of the deduplicated blocks.
ZFS stores an entry for every deduplicated block in the deduplication table (crossref:zfs[zfs-term-deduplication,DDT]).
A general rule of thumb is 5-6 GB of RAM per 1 TB of deduplicated data.
When the table no longer fits in memory, every write forces reads of table entries from disk, and performance degrades drastically.

Deduplication is not always beneficial when the data in a pool is not redundant.
ZFS can show potential space savings by simulating deduplication on an existing pool:

```
# zdb -S pool
Simulated DDT histogram:

bucket              allocated                       referenced
______   ______________________________   ______________________________
refcnt   blocks   LSIZE   PSIZE   DSIZE   blocks   LSIZE   PSIZE   DSIZE
------   ------   -----   -----   -----   ------   -----   -----   -----
     1    2.58M    289G    264G    264G    2.58M    289G    264G    264G
     2     206K   12.6G   10.4G   10.4G     430K   26.4G   21.6G   21.6G
     4    37.6K    692M    276M    276M     170K   3.04G   1.26G   1.26G
     8    2.18K   45.2M   19.4M   19.4M    20.0K    425M    176M    176M
    16      174   2.83M   1.20M   1.20M    3.33K   48.4M   20.4M   20.4M
    32       40   2.17M    222K    222K    1.70K   97.2M   9.91M   9.91M
    64        9     56K   10.5K   10.5K      865   4.96M    948K    948K
   128        2   9.50K      2K      2K      419   2.11M    438K    438K
   256        5   61.5K     12K     12K    1.90K   23.0M   4.47M   4.47M
    1K        2      1K      1K      1K    2.98K   1.49M   1.49M   1.49M
 Total    2.82M    303G    275G    275G    3.20M    319G    287G    287G

dedup = 1.05, compress = 1.11, copies = 1.00, dedup * compress / copies = 1.16
```

After `zdb -S` finishes analyzing the pool, it shows the space reduction ratio that activating deduplication would achieve.
In this case, `1.16` is a poor space saving ratio mainly provided by compression.
Activating deduplication on this pool would not save any amount of space, and is not worth the amount of memory required to enable deduplication.
Using the formula _ratio = dedup * compress / copies_, system administrators can plan the storage allocation, deciding whether the workload will contain enough duplicate blocks to justify the memory requirements.
If the data is reasonably compressible, the space savings may be good.

Fast dedup, a reworked implementation that lowers these costs, requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
Fast dedup batches deduplication table updates in an on-disk log and flushes them to the table in the background, reducing the random I/O that made classic deduplication slow.
The `dedup_table_quota` pool property sets a limit on the on-disk size of the table; ZFS stops adding new entries once the pool reaches the limit, and with the default value of `auto` the size of a dedicated dedup vdev serves as the quota.
The read-only `dedup_table_size` pool property reports the current size of the table.
`zpool ddtprune -p 30 pool` removes the oldest 30% of the table entries that provide no savings because only a single block references them; `-d _days_` instead prunes single-reference entries older than the given number of days.
`zpool status -DD pool` displays deduplication table statistics, including a histogram of blocks by reference count.
Storing the table on a dedicated crossref:zfs[zfs-zpool-special,dedup vdev] made of fast devices keeps lookups quick even when the table outgrows RAM.

Good practice is to enable compression first as compression also provides greatly increased performance.
Enable deduplication in cases where savings are considerable and with enough available memory for the crossref:zfs[zfs-term-deduplication,DDT].

### ZFS and Jails

Use `zfs jail` and the corresponding `jailed` property to delegate a ZFS dataset to a crossref:jails[jails,Jail].
`zfs jail _jailid_` attaches a dataset to the specified jail, and `zfs unjail` detaches it.
To control the dataset from within a jail, set the `jailed` property.
ZFS forbids mounting a jailed dataset on the host because it may have mount points that would compromise the security of the host.

A delegated dataset hands control of a whole subtree to the jail administrator, who can mount it, create child datasets, take snapshots, and change properties, all confined to that subtree.
For this to work, the jail needs the `allow.mount` and `allow.mount.zfs` parameters enabled and the `enforce_statfs` parameter set to a value lower than 2.
Refer to man:jail[8] for details on these parameters.

This example creates a dataset, marks it as jailed, and attaches it to the running jail _myjail_:

```
# zfs create mypool/jaildata
# zfs set jailed=on mypool/jaildata
# zfs jail myjail mypool/jaildata
```

The dataset then appears in `zfs list` inside the jail and is manageable there.
`zfs unjail myjail mypool/jaildata` returns control to the host.
See man:zfs-jail[8] for more information.

Starting with FreeBSD 15.0, man:jail[8] automates the attachment.
List the datasets to delegate in the `zfs.dataset` jail parameter, and man:jail[8] attaches them when the jail starts.
The datasets must already have `jailed=on` set, and the parameter requires `allow.mount.zfs`.
An [.filename]#/etc/jail.conf# entry using it looks like this:

[.programlisting]
```
myjail {
    path = "/usr/local/jails/myjail";
    host.hostname = "myjail.example.org";
    exec.start = "/bin/sh /etc/rc";
    exec.stop = "/bin/sh /etc/rc.shutdown";
    allow.mount;
    allow.mount.zfs;
    enforce_statfs = 1;
    zfs.dataset = "mypool/jaildata";
}
```

Setting the `zfs.mount_snapshot` jail parameter to 1 additionally lets users inside the jail access the contents of ZFS snapshots under the [.filename]#.zfs# directory of the delegated file systems.

## Delegated Administration

A comprehensive permission delegation system allows unprivileged users to perform ZFS administration functions.
For example, if each user's home directory is a dataset, users need permission to create and destroy snapshots of their home directories.
A user performing backups can get permission to use replication features.
ZFS allows a usage statistics script to run with access to only the space usage data for all users.
Delegating the ability to delegate permissions is also possible.
Permission delegation is possible for each subcommand and most properties.

### Delegating Dataset Creation

`zfs allow _someuser_ create _mydataset_` gives the specified user permission to create child datasets under the selected parent dataset.
A caveat: creating a new dataset involves mounting it.
That requires setting the FreeBSD `vfs.usermount` man:sysctl[8] to `1` to allow non-root users to mount a file system.
Another restriction aimed at preventing abuse: non-`root` users must own the mountpoint where the file system is to be mounted.

### Delegating Permission Delegation

`zfs allow _someuser_ allow _mydataset_` gives the specified user the ability to assign any permission they have on the target dataset, or its children, to other users.
If a user has the `snapshot` permission and the `allow` permission, that user can then grant the `snapshot` permission to other users.

## ZFS Native Encryption

ZFS supports native encryption of datasets and the data stored within them.
This was not always the case, as previous solutions relied on FreeBSD's GELI-based encryption.
While this approach is secure, it was not as easily portable to non-FreeBSD systems that lacked GELI support.
With ZFS native encryption, encrypted datasets can be used on other systems that support this pool feature without relying on third-party components or operating system-native encryption.

Another benefit of ZFS native encryption is that datasets do not need to be decrypted for administrative tasks such as snapshots, replication, or scrub operations.
ZFS data integrity checks work just as well with natively encrypted datasets, and compression also works on encrypted datasets.

Different datasets on the same pool can use separate keys independently.
Consider a central file server where different users store their data in encrypted home datasets.
User A has a different key than User B.
Both users can work side by side and choose to unencrypt their datasets as needed without knowing each other's decryption keys.
The decryption method can also differ completely between users without affecting one another.
This allows sensitive data from different users to be stored on the same pool while remaining protected by separate keys.

Before using ZFS native encryption, be aware of the following:

- Encryption is applied at the dataset level, not the pool level.
- Booting from encrypted ZFS datasets is not yet supported in FreeBSD's loader.
- Encryption can only be enabled when a dataset is created, not afterward.
- The block cipher, key length, and encryption mode cannot be changed after they have been set.
- ZFS does not encrypt metadata.

The last point may seem like a drawback compared to full-disk encryption.
However, it provides greater flexibility by allowing different keys to protect datasets within the same pool instead of requiring a single key or passphrase to unlock the entire pool.
Specifically, ZFS encrypts the following:

* file and zvol data,
* file attributes,
* ACLs,
* permission bits,
* directory listings,
* FUID mappings,
* userused/groupused data, and
* deduplicated data

Some ZFS metadata and information remains unencrypted, including the following:

* pool structure and name,
* dataset and snapshot names,
* dataset hierarchy,
* properties,
* file size,
* file holes, and
* deduplication tables

This unencrypted metadata allows ZFS to perform routine maintenance operations, such as `zpool scrub`, without first decrypting the data.
As a result, ZFS can detect and repair corrupted encrypted data without accessing the unencrypted file contents.

To encrypt existing unencrypted data, copy it to a dataset with encryption enabled.
This allows data to be migrated to a secure location within the pool, provided the passphrase is supplied to authorize access.
Typically, this is done by loading the encryption key into memory after confirming knowledge of a secret such as a passphrase.
Once the key has been loaded, the dataset contents become accessible for reading and writing.
To re-secure the dataset, unload the key from memory.
ZFS then makes the dataset inaccessible until the key is loaded again.

When encryption is enabled, some ZFS operations behave differently.
ZFS applies compression before encryption to preserve compression ratios.
While ZFS normally uses 256-bit checksums, encryption replaces them with a 128-bit checksum and a 128-bit Message Authentication Code (MAC) provided by the encryption suite.
This provides additional protection against malicious data modification.

When deduplication is used together with encryption, ZFS performs deduplication only within the encrypted dataset, its snapshots, and its clones.
This prevents information from leaking between encrypted datasets.
The tradeoff is lower deduplication efficiency because ZFS cannot compare checksums across the entire pool.
Even so, deduplication combined with encryption still reveals which blocks are identical and incurs additional CPU overhead for each block written.

Other limitations apply when using ZFS encryption.
The `embedded_data` feature cannot be used with encryption.
Datasets with encryption enabled also cannot have the `copies` property set to 3, because the implementation stores encrypted metadata in the location where the third copy would normally reside.

### Creating an Encrypted Dataset

ZFS encryption is enabled by setting the `encryption=on` property when creating a dataset.
Setting this property outside of a `zfs create` command does not enable encryption retroactively, as it only takes effect during dataset creation.
In the following example, a passphrase is used when mounting the encrypted dataset after it has been created.

```
# zfs create -o encryption=on -o keyformat=passphrase -o keylocation=prompt zroot/secretdata
Enter passphrase:
Re-enter passphrase:
```

If the passphrase is shorter than eight characters, ZFS rejects it and does not create the dataset.
After the passphrase has been entered correctly twice, ZFS creates and mounts the dataset in the pool.

Any data stored in the encrypted dataset remains encrypted while it resides there.
Copying data from an encrypted dataset to an unencrypted location decrypts the data during the copy operation.
The newly created dataset can then be mounted at a different location if necessary.

```
# zfs set mountpoint=/secretdata zroot/secretdata
# echo "Hello FreeBSD!" > /secretdata/message
# cat /secretdata/message
Hello FreeBSD!
```

As expected, the data is currently available for reading and writing by anyone who has access to the dataset.

### Properties of Encrypted Datasets

Listing the ZFS native encryption properties for a dataset is done with the following command:

```
# zfs get encryption,keylocation,keyformat zroot/secretdata
NAME              PROPERTY     VALUE        SOURCE
zroot/secretdata  encryption   aes-256-gcm  -
zroot/secretdata  keylocation  prompt       local
zroot/secretdata  keyformat    passphrase   -
```

The `encryption` property shows `aes-256-gcm`, which is currently the default encryption method used by ZFS.
As indicated by the `SOURCE` column, neither this property nor the `keyformat` property can be changed using `zfs set` after the dataset has been created.
See the crossref:zfs[zfs-change-encryption-key,changing the encryption key] section for information on how to modify some of these properties.
The following table lists the encryption-related properties used by ZFS:

[.informaltable]
[cols="10%,90%"]
|===

|[[zfs-term-encryptionroot]]encryptionroot
|The dataset from which the current dataset inherits its encryption key.
Dataset clones share the encryption key of their originating dataset.

|[[zfs-term-keyformat]]keyformat
a|The format of the encryption key. Possible values are: `raw`, `hex`, and `passphrase`. Both `raw` and `hex` keys must be 32 bytes long and contain random values.
|[[zfs-term-encryption]]encryption
a|The cipher used for encryption, consisting of the block cipher, key length, and encryption mode. Both the `encryption` and `keyformat` properties must be specified when the dataset is created. Possible values for the `encryption` property are:

 * `off` (default),
 * `on`,
 * `aes-128-ccm`,
 * `aes-192-ccm`,
 * `aes-256-ccm`,
 * `aes-128-gcm`,
 * `aes-192-gcm`, and
 * `aes-256-gcm` (current standard when `on` is set).

This property cannot be changed once it has been set.

|[[zfs-term-keystatus]]keystatus
a|Indicates whether an encryption key has been successfully loaded. Possible values are `none`, `available`, and `unavailable`.

|[[zfs-term-keylocation]]keylocation
a|Specifies the location from which to load the encryption key. Possible values are:

* `prompt`,
* `file://path/to/file`,
* `http://some.address`, and
* `https://other.address`

|[[zfs-term-pbkdf2iters]]pbkdf2iters
a|The number of iterations used when deriving an encryption key from a passphrase. This forces an attacker to perform a large number of computationally expensive hash operations. As computing power increases, this value should also be increased from its current default of 350000.
|===

### Unloading the Encryption Key

Protecting the data stored in an encrypted dataset requires two steps: first unmount the dataset, then unload the encryption key from memory.
This distinction is important.
An unmounted dataset is not protected if its encryption key remains loaded in memory.
Always run `zfs unload-key` to protect the data.
To access the dataset again, load the key and provide the passphrase as described in the crossref:zfs[zfs-load-encryption-key,loading the encryption key] section.
ZFS prevents `zfs unload-key` from running while the dataset is still mounted.

```
# zfs unmount zroot/secretdata
# zfs unload-key zroot/secretdata
```

Running `zfs unload-key` multiple times results in an error indicating that the key has already been unloaded.

### Loading the Encryption Key

Before an encrypted dataset can be used like any other dataset, its encryption key must be loaded and the passphrase provided.
At this point, the `keystatus` property is still set to `unavailable`, and mounting the dataset fails because the key has not yet been loaded:

```
# zfs get keystatus zroot/secretdata
NAME              PROPERTY   VALUE        SOURCE
zroot/secretdata  keystatus  unavailable  -
# zfs mount zroot/secretdata
cannot mount 'zroot/secretdata': encryption key not loaded
```

This indicates that the dataset is encrypted and requires an encryption key.
To mount the dataset, run `zfs load-key` and provide the passphrase when prompted:

```
# zfs load-key zroot/secretdata
Enter passphrase for 'zroot/secretdata':
# zfs get keystatus zroot/secretdata
NAME              PROPERTY   VALUE      SOURCE
zroot/secretdata  keystatus  available  -
```

Next, mount the dataset to make it accessible through the filesystem hierarchy:

```
# zfs mount zroot/secretdata
# mount|grep secretdata
zroot/secretdata on /secretdata (zfs, local, noatime, nfsv4acls)
```

To load multiple encryption keys recursively, specify the `-r` option with `zfs load-key`.
If a key has already been loaded, ZFS reports this with an error message.

```
# zfs load-key zroot/secretdata
Key load error: Key already loaded for 'zroot/secretdata'.
```

The `keystatus` property also confirms that the key has been loaded by reporting the value `available`.
To verify whether a passphrase is correct without loading the key, use the `-n` option to perform a dry run.

### Changing the Encryption Key

ZFS also supports changing encryption keys, such as replacing a passphrase.
This operation does not require re-encrypting the dataset.
Run the following command to change the encryption passphrase:

```
# zfs change-key zroot/secretdata
Enter new passphrase for 'zroot/secretdata':
Re-enter new passphrase for 'zroot/secretdata':
```

Running `zfs change-key` requires the current key to be loaded.
If it is not, ZFS still prompts for the new key but then displays a warning that the current key has not been loaded.

The `zfs change-key` command can also modify the `keylocation`, `keyformat`, and `pbkdf2iters` properties by specifying them with the `-o` option.
Running `zfs change-key` on an encrypted child dataset makes it an encryption root if it is not one already.
To prevent this behavior and continue inheriting the parent's key, specify the `-i` option.

Be aware that changing the encryption key of a parent dataset also changes the key for child datasets that inherit it.
Consequently, those child datasets continue to use the parent's encryption key.
If a child dataset should use a different key, either specify a different `keyformat` when creating it or run `zfs change-key` on the child dataset.
Doing so creates a new encryption root for the child and breaks its encryption inheritance from the parent.

ZFS clones of an encrypted dataset always use the encryption key of their origin dataset.
As a result, the `keystatus`, `keyformat`, `keylocation`, and `pbkdf2iters` properties are not inherited like other dataset properties.
Instead, they use the values defined by the encryption root.
To determine the encryption root, use the read-only `encryptionroot` property.

If an attacker compromises an encryption key, changing the passphrase with `zfs change-key` does not necessarily protect existing or newly written data.
New data continues to be encrypted with the same master key as the existing data.
If an attacker obtains both a user key and its corresponding wrapped master key, running `zfs change-key` does not overwrite the previous master key on disk.
As a result, the old master key may remain available for forensic analysis for an indeterminate period.

If a master key has been compromised, the preferred solution is to securely erase the underlying storage devices and create a new pool.
Afterwards, restore the data from a backup to the new pool.
Alternatively, create a new encrypted dataset, migrate the data using `zfs send` and `zfs receive`, and then run `zpool trim --secure` to erase the freed space.
If the underlying hardware does not support secure TRIM, use `zpool initialize` instead.

### Sending Encrypted Datasets

ZFS replication is based on sending dataset snapshots, which can also be created from encrypted datasets.
The resulting snapshots remain encrypted.

```
# zfs snapshot zroot/secretdata@snap1
```

In addition to crossref:zfs[zfs-send-ssh,sending encrypted backups over SSH], using the `-w` (raw) option with `zfs send` transfers the encrypted data blocks to the target pool.
A raw send provides several advantages:

* the receiving system never sees plaintext data.
* the receiving system does not require the passphrase since no decryption takes place.
* Backups can be sent without first loading the encryption key.
* an untrusted system can receive the encrypted data but cannot decrypt or modify it without the encryption key.

To send the snapshot created above as a raw stream to the dataset `secret` in the pool `backup`, enter the following command:

```
# zfs send -w zroot/secretdata@snap1 | zfs recv backup/secret
```

Without the `-w` option, `zfs send` transmits the data in unencrypted form.
The receiving system may then re-encrypt the data using a different key.
However, doing so prevents future incremental raw sends to that destination.

### Loading Encryption Keys at Boot

The `zfskeys` man:rc[8] script loads encryption keys at boot for encrypted datasets whose `keylocation` property points to a key file with a `file://` URL.
The script runs after pool import and before mounting the file systems, so datasets handled this way mount automatically during the normal ZFS startup.
The script does not handle datasets with `keylocation=prompt`; load their keys manually with `zfs load-key` after the system has booted.

To switch the dataset created earlier from a passphrase to a key file, generate 32 bytes of random data as the new key, restrict access to the key file, and change the encryption key of the dataset:

```
# dd if=/dev/random of=/root/secretdata.key bs=32 count=1
# chmod 600 /root/secretdata.key
# zfs change-key -o keyformat=raw -o keylocation=file:///root/secretdata.key zroot/secretdata
```

Enable the script in [.filename]#/etc/rc.conf#:

```
# sysrc zfskeys_enable="YES"
```

By default, the script loads the keys of all encrypted datasets with a `file://` key location.
To restrict key loading to specific datasets, list them in `zfskeys_datasets`, separated by spaces:

```
# sysrc zfskeys_datasets="zroot/secretdata"
```

[WARNING]
====
Anyone able to read the key file can decrypt the dataset.
Keep the key file owned by `root` with mode `600`, and store it on storage that is itself protected, such as an encrypted root file system or removable media that is only connected during boot.
====

## Boot Environments

A boot environment is a bootable crossref:zfs[zfs-term-clone,clone] of the dataset tree that contains the operating system.
On systems installed with the Root-on-ZFS layout, these datasets live under `zroot/ROOT`, with the running system in `zroot/ROOT/default`.
Creating a boot environment snapshots and clones the root datasets, which completes in seconds and consumes almost no space until the environments start to diverge.

Manage boot environments with man:bectl[8].
Create a new environment before a major change, such as an operating system or large package upgrade:

```
# bectl create beforeupgrade
# bectl list
BE            Active Mountpoint Space Created
default       NR     /          2.43G 2026-07-11 11:26
beforeupgrade -      -          328K  2026-07-11 11:31
```

In the `Active` column, `N` marks the environment in use now, and `R` marks the one that becomes active on reboot.

Perform the upgrade with man:freebsd-update[8] or man:pkg[8] as usual.
The upgrade modifies the active environment, while `beforeupgrade` preserves the system as it was.
If the upgraded system fails to boot or misbehaves, reboot and select `beforeupgrade` from the `Boot Environments` menu of the FreeBSD loader.
Selecting an environment in the loader menu affects the current boot only.
To make the rollback permanent, activate the environment:

```
# bectl activate beforeupgrade
```

Running `bectl activate -t _beName_` instead activates an environment for the next boot only, which is useful when testing changes on a remote system.

To inspect or repair the contents of an inactive environment without booting it, mount it at a temporary location:

```
# bectl mount beforeupgrade
/tmp/be_mount.c1Xk
# bectl umount beforeupgrade
```

Destroy an environment that is no longer needed to reclaim the space it uses:

```
# bectl destroy beforeupgrade
```

[TIP]
====
Creating a boot environment before every man:freebsd-update[8] upgrade or large man:pkg[8] operation provides an instant way back to a known-good system without restoring from backups.
====

### Boot Environments and Applications

A boot environment contains only the datasets under `zroot/ROOT`.
On the default Root-on-ZFS layout that includes the whole root file system with [.filename]#/usr/local# and [.filename]#/var/db#, so installed packages and their metadata roll back together with the operating system.
Datasets outside `zroot/ROOT`, such as `zroot/home`, `zroot/var/log`, and `zroot/var/mail`, are shared: every environment sees the same files, and activating an older environment does not return them to an earlier state.

Plan the dataset layout around this split before relying on boot environments.
Data that must survive a rollback, such as the databases of an application installed from packages, belongs on its own dataset outside `zroot/ROOT`:

```
# zfs create -o mountpoint=/var/db/postgres zroot/pgdata
```

With this layout, rolling back to an older environment returns the database server binaries to their previous version while the database contents remain untouched.
The reverse also holds: files written to shared datasets while testing a new environment persist after switching back, so boot environments do not replace crossref:zfs[zfs-zfs-snapshot,snapshots] of those datasets.

## Advanced Topics

### Tuning

Adjust tunables to make ZFS perform best for different workloads.
FreeBSD exposes the ZFS kernel tunables as man:sysctl[8] variables under `vfs.zfs`; man:zfs[4] documents every tunable and its default value.
Set values that must apply from boot in [.filename]#/boot/loader.conf#; adjust runtime-changeable values with man:sysctl[8] and make them permanent in [.filename]#/etc/sysctl.conf#.

* `_vfs.zfs.arc.max_` - Upper size of the crossref:zfs[zfs-term-arc,ARC].
The default of `0` lets ZFS size the ARC automatically based on the amount of installed memory.
Use a lower value if the system runs any other daemons or processes that may require memory; see crossref:zfs[zfs-advanced-arc,ARC Sizing and Monitoring] for guidance.
Adjust this value at runtime with man:sysctl[8] and set it in [.filename]#/boot/loader.conf# or [.filename]#/etc/sysctl.conf#.
* `_vfs.zfs.arc.min_` - Lower size of the crossref:zfs[zfs-term-arc,ARC].
The default of `0` lets ZFS choose a small minimum automatically.
Increase this value to prevent other applications from pressuring out the entire ARC.
Adjust this value at runtime with man:sysctl[8] and set it in [.filename]#/boot/loader.conf# or [.filename]#/etc/sysctl.conf#.
* `_vfs.zfs.arc.meta_balance_` - Balance between caching metadata and file data in the crossref:zfs[zfs-term-arc,ARC]; values above `100` increasingly favor metadata, and the default is `500`.
Increase this value if the workload involves operations on a large number of files and directories, or frequent metadata operations, at the cost of less file data fitting in the ARC.
This tunable replaces `vfs.zfs.arc.meta_limit`, which OpenZFS 2.2 removed.
Adjust this value at any time with man:sysctl[8].
* `_vfs.zfs.vdev.min_auto_ashift_` - Lower `ashift` (sector size) used automatically at pool creation time.
The value is a power of two.
The default value of `9` represents `2^9 = 512`, a sector size of 512 bytes.
To avoid _write amplification_ and get the best performance, set this value to the largest sector size used by a device in the pool.
+
See crossref:zfs[zfs-zpool-create,Creating and Destroying Storage Pools] for why pools on 4 KB-sector drives should use an `ashift` of 12.
* `_vfs.zfs.prefetch.disable_` - Disable prefetch.
A value of `0` enables and `1` disables it.
The default is `0`.
Prefetch works by reading larger blocks than requested into the crossref:zfs[zfs-term-arc,ARC] in hopes to soon need the data.
If the workload has a large number of random reads, disabling prefetch may actually improve performance by reducing unnecessary reads.
Adjust this value at any time with man:sysctl[8].
* `_vfs.zfs.txg.timeout_` - Upper number of seconds between crossref:zfs[zfs-term-txg,transaction group]s.
The current transaction group writes to the pool and a fresh transaction group starts if this amount of time elapses since the previous transaction group.
A transaction group may trigger earlier if writing enough data.
The default value is 5 seconds.
A larger value may improve read performance by delaying asynchronous writes, but this may cause uneven performance when writing the transaction group.
Adjust this value at any time with man:sysctl[8].
* `_vfs.zfs.l2arc.write_max_` - Limit the amount of data written to the crossref:zfs[zfs-term-l2arc,L2ARC] per second.
This tunable extends the longevity of SSDs by limiting the amount of data written to the device.
Adjust this value at any time with man:sysctl[8].
* `_vfs.zfs.l2arc.write_boost_` - Adds the value of this tunable to `vfs.zfs.l2arc.write_max` and increases the write speed to the SSD until evicting the first block from the crossref:zfs[zfs-term-l2arc,L2ARC].
This "Turbo Warmup Phase" reduces the performance loss from an empty L2ARC after a reboot.
Adjust this value at any time with man:sysctl[8].
* `_vfs.zfs.l2arc.rebuild_enabled_` - Make the contents of the crossref:zfs[zfs-term-l2arc,L2ARC] persist across reboots.
With the default of `1`, ZFS rebuilds the L2ARC from the log blocks stored on the cache device when importing a pool, avoiding the long warm-up period an empty cache would otherwise need.
Set this value to `0` to always start with an empty L2ARC.
* `_vfs.zfs.vdev.max_active_` - Upper number of I/O requests active on each device in the pool.
A higher value keeps the device command queues full and may give higher throughput.
A lower value reduces latency.
Adjust this value at any time with man:sysctl[8].
* `_vfs.zfs.vdev.*_min_active_` and `_vfs.zfs.vdev.*_max_active_` - Lower and upper number of concurrent I/O requests the scheduler issues to each device for every I/O class: `sync_read`, `sync_write`, `async_read`, `async_write`, `scrub`, and others.
These per-class limits replace the delay-based crossref:zfs[zfs-term-scrub,scrub] and crossref:zfs[zfs-term-resilver,resilver] throttling found in older versions of ZFS.
For example, increasing `vfs.zfs.vdev.scrub_max_active` lets a scrub use a larger share of each device's queue, finishing sooner at the cost of foreground I/O latency.
* `_vfs.zfs.resilver_min_time_ms_` - Lower amount of time, in milliseconds, that a crossref:zfs[zfs-term-resilver,resilver] spends working between transaction group flushes; the default is `3000` (3 seconds).
Increase this value to complete a resilver sooner when a degraded pool is at risk of losing another device, at the cost of slowing down normal pool operation.
Adjust this value at any time with man:sysctl[8].

### ARC Sizing and Monitoring

ZFS keeps recently and frequently used data and metadata in RAM in the crossref:zfs[zfs-term-arc,ARC].
The ARC grows on demand up to `vfs.zfs.arc.max` and shrinks again when other programs need memory, so on a dedicated storage server it is normal for most of the RAM to be in use.
The ARC stores blocks in their compressed on-disk form and decompresses them on access.
This _compressed ARC_ lets the same amount of RAM cache more data, increasing the effective hit rate.

man:top[1] shows the current ARC size in its memory summary line.
The `kstat.zfs.misc.arcstats` man:sysctl[8] tree exposes detailed statistics, including the current size, the target maximum, and hit and miss counters:

```
% sysctl kstat.zfs.misc.arcstats.size kstat.zfs.misc.arcstats.c_max kstat.zfs.misc.arcstats.hits kstat.zfs.misc.arcstats.misses
kstat.zfs.misc.arcstats.size: 8963041280
kstat.zfs.misc.arcstats.c_max: 15843122176
kstat.zfs.misc.arcstats.hits: 954912441
kstat.zfs.misc.arcstats.misses: 21356847
```

package:filesystems/zfs-stats[] summarizes these statistics in a human-readable report.

The ARC yields memory under pressure, but on systems that share RAM between ZFS and other large consumers such as databases, virtual machines, or jails, the competition can cause uneven performance on both sides.
Capping the ARC leaves a predictable amount of memory for the other workloads.
For example, to limit the ARC to 8 GB, add this line to [.filename]#/boot/loader.conf#:

[.programlisting]
```
vfs.zfs.arc.max="8G"
```

Changing `vfs.zfs.arc.max` with man:sysctl[8] takes effect immediately, although shrinking a warm ARC frees memory gradually.

### Synchronous Writes, the ZIL, and SLOG

Every pool has a crossref:zfs[zfs-term-zil,ZIL].
Applications that request synchronous semantics with man:fsync[2] or the `O_SYNC` flag do not get an acknowledgment until ZFS commits the corresponding intent log record to stable storage.
By default the ZIL lives on the pool's regular vdevs, so every synchronous write competes with normal pool I/O.
Asynchronous writes bypass the ZIL and are written with the next crossref:zfs[zfs-term-txg,transaction group].

A dedicated crossref:zfs[zfs-term-vdev-log,log] vdev, often called a _SLOG_ (separate log), moves the ZIL to a fast device:

```
# zpool add mypool log mirror nda0 nda1
```

A SLOG helps only workloads that generate a lot of synchronous writes, such as NFS servers and databases.
It makes no difference for purely asynchronous workloads.

A few gigabytes of SLOG capacity is plenty: the ZIL holds at most a few seconds of incoming writes, roughly one transaction group's worth, before ZFS writes the data to its final location in the pool.
Choose SSDs with power-loss protection and low sustained write latency, and mirror the log devices.
ZFS reads the ZIL only after a crash, so losing an unmirrored SLOG together with a system crash loses the writes that were acknowledged but not yet committed to the pool.

The `sync` dataset property controls synchronous write behavior:

* `sync=standard` (the default) commits synchronous writes to the ZIL and asynchronous writes with the next transaction group.
* `sync=always` treats every write as synchronous, trading performance for safety that helps only applications which fail to request synchronous writes when they should.
* `sync=disabled` treats every write as asynchronous.

[WARNING]
====
With `sync=disabled`, ZFS acknowledges synchronous writes before they reach stable storage.
The pool itself stays consistent, but after a crash or power failure, applications and NFS clients silently lose up to a few seconds of data they believed was safely written.
Do not use `sync=disabled` for databases, NFS exports, or any other data that matters.
====

The `logbias` property tunes how ZFS uses the log: `logbias=latency` (the default) favors the SLOG to minimize commit latency, while `logbias=throughput` writes synchronous data directly to the main pool, reserving SLOG capacity for latency-sensitive datasets.
See man:zfsprops[7] for details.

### Direct I/O

[NOTE]
====
Direct I/O requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
====

The `direct` dataset property controls how ZFS handles requests made with the `O_DIRECT` flag:

* `direct=standard` (the default) honors `O_DIRECT`: properly aligned reads and writes bypass the crossref:zfs[zfs-term-arc,ARC].
* `direct=always` treats every properly aligned read or write as a direct request.
* `direct=disabled` silently ignores `O_DIRECT` and handles every request through the ARC.

Direct I/O avoids the memory copies and caching overhead of the ARC.
On pools of very fast NVMe devices this overhead can dominate the cost of the I/O itself, and applications that maintain their own caches, such as databases, waste RAM by caching the same data twice.
For such workloads, direct I/O can increase throughput and reduce memory use.

ZFS still verifies checksums for direct reads and writes, so data integrity protection is unchanged.
Direct writes must be aligned to the dataset `recordsize`; ZFS silently redirects the unaligned portion of a request through the ARC.
See man:zfsprops[7] for the full alignment rules and restrictions.

### `recordsize` and `volblocksize`

The `recordsize` property sets the largest block ZFS uses to store a file in a dataset, 128 KB by default.
Matching the block size to the workload's I/O pattern avoids reading and writing more data than the application asked for.

For databases that perform small random reads and writes, set `recordsize` to the database page size, typically 8 KB or 16 KB, before creating the database files.
For datasets storing large media files or backup streams that are read and written sequentially, `recordsize=1M` reduces metadata overhead and improves compression.
Volumes use the `volblocksize` property instead, which defaults to 16 KB and cannot change after creating the volume.

Changing `recordsize` affects newly written files only; existing files keep their original block size.
Not even crossref:zfs[zfs-zfs-rewrite,`zfs rewrite`] applies a new `recordsize` to existing files, as property changes that affect the logical block size have no effect on rewritten blocks; copy the files anew to store them with the new value.

## Further Resources

* https://openzfs.github.io/openzfs-docs/[OpenZFS Documentation], including the Performance and Tuning guides
* https://openzfs.org/[OpenZFS]
* man:zfs[4] describes every kernel tunable, man:zpoolconcepts[7] describes vdev types and pool layout, and man:zfsprops[7] describes every dataset property
* Snapshot and replication automation tools from the Ports Collection:
** package:filesystems/zrepl[] - a replication daemon supporting push and pull setups, automatic snapshot management, and resumable transfers
** package:sysutils/sanoid[] - policy-driven snapshot management, with the bundled `syncoid` handling replication over SSH
** package:filesystems/zfstools[] - automatic snapshot rotation in the style of the OpenSolaris auto-snapshot service, run from man:cron[8]
** package:filesystems/zap[] - simple snapshot maintenance and remote replication, configured through ZFS properties instead of a configuration file

## ZFS Features and Terminology

ZFS is fundamentally different from traditional file systems.
ZFS combines the roles of file system and volume manager, enabling the addition of new storage devices to a live system and making the new space available on the existing file systems in that pool at once.
By combining the traditionally separate roles, ZFS overcomes previous limitations that prevented RAID groups from growing.
A _vdev_ is a top level device in a pool and can be a simple disk or a RAID transformation such as a mirror or RAID-Z array.
ZFS file systems (called _datasets_) each have access to the combined free space of the entire pool.
Used blocks from the pool decrease the space available to each file system.
This approach avoids the common pitfall with extensive partitioning where free space becomes fragmented across the partitions.

[.informaltable]
[cols="10%,90%"]
|===

|[[zfs-term-pool]]pool
|A storage _pool_ is the most basic building block of ZFS. A pool consists of one or more vdevs, the underlying devices that store the data. A pool is then used to create one or more file systems (datasets) or block devices (volumes).
These datasets and volumes share the pool of remaining free space. Each pool is uniquely identified by a name and a GUID. Pools created by modern OpenZFS are at pool version 5000; from that version on, individual capabilities are managed by _feature flags_ rather than the version number. See man:zpool-features[7] and crossref:zfs[zfs-zpool-upgrade,Upgrading a Storage Pool] for details.

|[[zfs-term-vdev]]vdev Types
a|A pool consists of one or more vdevs, which themselves are a single disk or a group of disks, transformed to a RAID. When using a lot of vdevs, ZFS spreads data across the vdevs to increase performance and maximize usable space. All vdevs must be at least 64 MB in size.

* [[zfs-term-vdev-disk]] _Disk_ - The most basic vdev type is a standard block device. This can be an entire disk (such as [.filename]#/dev/ada0#) or a partition ([.filename]#/dev/ada0p3#). On FreeBSD, there is no performance penalty for using a partition rather than the entire disk. This differs from recommendations made by the Solaris documentation.
+
[CAUTION]
====
Using an entire disk as part of a bootable pool is strongly discouraged, as this may render the pool unbootable.
Likewise, you should not use an entire disk as part of a mirror or RAID-Z vdev.
Reliably determining the size of an unpartitioned disk at boot time is impossible and there's no place to put in boot code.
====

* [[zfs-term-vdev-file]] _File_ - Regular files may make up ZFS pools, which is useful for testing and experimentation. Use the full path to the file as the device path in `zpool create`.
* [[zfs-term-vdev-mirror]] _Mirror_ - When creating a mirror, specify the `mirror` keyword followed by the list of member devices for the mirror. A mirror consists of two or more devices, writing all data to all member devices. A mirror vdev will hold as much data as its smallest member. A mirror vdev can withstand the failure of all but one of its members without losing any data.
+
[NOTE]
====
To upgrade a regular single disk vdev to a mirror vdev at any time, use `zpool crossref:zfs[zfs-zpool-attach,attach]`.
====

* [[zfs-term-vdev-raidz]] _RAID-Z_ - ZFS uses RAID-Z, a variation on standard RAID-5 that offers better distribution of parity and eliminates the "RAID-5 write hole" in which the data and parity information become inconsistent after an unexpected restart. ZFS supports three levels of RAID-Z which provide varying levels of redundancy in exchange for decreasing levels of usable storage. ZFS uses RAID-Z1 through RAID-Z3 based on the number of parity devices in the array and the number of disks which can fail before the pool stops being operational.
+
In a RAID-Z1 configuration with four disks, each 1 TB, usable storage is 3 TB and the pool will still be able to operate in degraded mode with one faulted disk. If another disk goes offline before replacing and resilvering the faulted disk would result in losing all pool data.
+
In a RAID-Z3 configuration with eight disks of 1 TB, the volume will provide 5 TB of usable space and still be able to operate with three faulted disks. The traditional recommendation is no more than nine disks in a single vdev. If more disks make up the configuration, the recommendation is to divide them into separate vdevs and stripe the pool data across them.
+
A configuration of two RAID-Z2 vdevs consisting of 8 disks each would create something like a RAID-60 array. A RAID-Z group's storage capacity is about the size of the smallest disk multiplied by the number of non-parity disks. Four 1 TB disks in RAID-Z1 has an effective size of about 3 TB, and an array of eight 1 TB disks in RAID-Z3 will yield 5 TB of usable space.
+
Growing a raidz vdev one disk at a time is possible with crossref:zfs[zfs-zpool-raidz-expansion,RAID-Z expansion], which requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
* [[zfs-term-vdev-draid]] _dRAID_ - A variant of RAID-Z that distributes data, parity, and spare capacity across all member disks using fixed-width stripes. Instead of dedicated hot spare disks, dRAID provides _distributed spares_: spare capacity spread over every member disk, allowing a failed disk to rebuild sequentially onto all remaining disks at once and restoring redundancy much faster than a traditional resilver onto a single spare. Specify a dRAID vdev as `draid[parity][:datad][:childrenc][:sparess]`, as described in man:zpoolconcepts[7]. See crossref:zfs[zfs-zpool-draid,dRAID Pools] for details.
* [[zfs-term-vdev-spare]] _Spare_ - ZFS has a special pseudo-vdev type for keeping track of available hot spares. When man:zfsd[8] is enabled, ZFS deploys installed hot spares automatically to replace failed devices; otherwise, configure them manually to replace the failed device using `zpool replace`. See crossref:zfs[zfs-zpool-spares,Hot Spares and Automatic Replacement with zfsd] for details.
* [[zfs-term-vdev-log]] _Log_ - Every pool has a ZFS Intent Log (crossref:zfs[zfs-term-zil,ZIL]), stored on the regular pool devices by default. A dedicated log vdev, often called a SLOG, moves the intent log to a separate device, typically an SSD. Having a dedicated log device improves the performance of applications with a high volume of synchronous writes like databases. Mirroring of log devices is possible, but RAID-Z is not supported. If using a lot of log devices, writes will be load-balanced across them. See crossref:zfs[zfs-advanced-zil-slog,"Synchronous Writes, the ZIL, and SLOG"] for details.
* [[zfs-term-vdev-cache]] _Cache_ - Adding a cache vdev to a pool will add the storage of the cache to the crossref:zfs[zfs-term-l2arc,L2ARC]. Mirroring cache devices is impossible. Since a cache device stores only new copies of existing data, there is no risk of data loss.
* [[zfs-term-vdev-special]] _Special/Dedup_ - Allocation class vdevs that store pool metadata, optionally small file blocks (controlled by the `special_small_blocks` dataset property), and deduplication tables on fast devices such as SSDs, speeding up a pool of slower disks. These vdevs are pool-critical: losing a special or dedup vdev loses the pool, so give them the same level of redundancy as the data vdevs. See crossref:zfs[zfs-zpool-special,Special Allocation Classes] for details.

|[[zfs-term-txg]] Transaction Group (TXG)
|Transaction Groups are the way ZFS groups blocks changes together and writes them to the pool. Transaction groups are the atomic unit that ZFS uses to ensure consistency. ZFS assigns each transaction group a unique 64-bit consecutive identifier. There can be up to three active transaction groups at a time, one in each of these three states:

* _Open_ - A new transaction group begins in the open state and accepts new
  writes. There is always a transaction group in the open state, but the
  transaction group may refuse new writes if it has reached a limit. Once the
  open transaction group has reached a limit, or reaching the
  crossref:zfs[zfs-advanced-tuning,`vfs.zfs.txg.timeout`], the transaction group advances to the next state.
* _Quiescing_ - A short state that allows any pending operations to finish without blocking the creation of a new open transaction group. Once all the transactions in the group have completed, the transaction group advances to the final state.
* _Syncing_ - Write all the data in the transaction group to stable storage.
  This process will in turn change other data, such as metadata and space maps,
  that ZFS will also write to stable storage. The process of syncing involves
  several passes. On the first and biggest, all the changed data blocks; next
  come the metadata, which may take several passes to complete. Since allocating
  space for the data blocks generates new metadata, the syncing state cannot
  finish until a pass completes that does not use any new space. The syncing
  state is also where _synctasks_ complete. Synctasks are administrative
  operations such as creating or destroying snapshots and datasets that complete
  the uberblock change. Once the sync state completes the transaction group in
  the quiescing state advances to the syncing state. All administrative
  functions, such as crossref:zfs[zfs-term-snapshot,`snapshot`] write as part of the transaction group. ZFS adds a created synctask to the open transaction group, and that group advances as fast as possible to the syncing state to reduce the latency of administrative commands.

|[[zfs-term-arc]]Adaptive Replacement Cache (ARC)
|ZFS uses an Adaptive Replacement Cache (ARC), rather than a more traditional Least Recently Used (LRU) cache. An LRU cache is a simple list of items in the cache, sorted by how recently object was used, adding new items to the head of the list. When the cache is full, evicting items from the tail of the list makes room for more active objects. An ARC consists of four lists; the Most Recently Used (MRU) and Most Frequently Used (MFU) objects, plus a ghost list for each. These ghost lists track evicted objects to prevent adding them back to the cache. This increases the cache hit ratio by avoiding objects that have a history of occasional use. Another advantage of using both an MRU and MFU is that scanning an entire file system would evict all data from an MRU or LRU cache in favor of this freshly accessed content. With ZFS, there is also an MFU that tracks the most frequently used objects, and the cache of the most commonly accessed blocks remains.

|[[zfs-term-l2arc]]L2ARC
|L2ARC is the second level of the ZFS caching system. RAM stores the primary
ARC. Since the amount of available RAM is often limited, ZFS can also use
crossref:zfs[zfs-term-vdev-cache,cache vdevs]. Solid State Disks (SSDs) are
often used as these cache devices due to their higher speed and lower latency
compared to traditional spinning disks. L2ARC is entirely optional, but having
one will increase read speeds for cached files on the SSD instead of having to
read from the regular disks. L2ARC can also speed up
crossref:zfs[zfs-term-deduplication,deduplication] because a deduplication table
(DDT) that does not fit in RAM but does fit in the L2ARC will be much faster
than a DDT that must read from disk.
Since OpenZFS 2.0, the L2ARC is persistent: after a reboot, ZFS rebuilds the cache contents from the headers stored on the cache device instead of starting with an empty cache.
Limits on the data rate added to the cache devices prevent prematurely wearing out SSDs with extra writes.
Until the cache is full (the first block evicted to make room), writes to the L2ARC limit to the sum of the write limit and the boost limit, and afterwards limit to the write limit.
A pair of man:sysctl[8] values control these rate limits: `vfs.zfs.l2arc.write_max` controls the number of bytes written to the cache per second, while `vfs.zfs.l2arc.write_boost` adds to this limit until the first eviction from the cache.
See crossref:zfs[zfs-advanced-tuning,Tuning] for details.

|[[zfs-term-zil]]ZIL
|The ZFS Intent Log (ZIL) is the on-disk record that ZFS uses to replay synchronous writes after a crash. Every pool has a ZIL; by default it occupies a small amount of space on the regular pool devices. When an application requests a synchronous write (a guarantee that the data is stored to disk rather than merely cached for later writes), ZFS commits the data to the ZIL first and flushes it out to the regular storage with the next transaction group. Moving the ZIL to a dedicated crossref:zfs[zfs-term-vdev-log,log vdev] (SLOG) on a device faster than the main storage, such as an SSD, greatly reduces latency and improves performance. Synchronous workloads like databases will profit from a fast ZIL alone. Regular asynchronous writes such as copying files will not use the ZIL at all. See crossref:zfs[zfs-advanced-zil-slog,"Synchronous Writes, the ZIL, and SLOG"] for details.

|[[zfs-term-cow]]Copy-On-Write
|Unlike a traditional file system, ZFS writes a different block rather than overwriting the old data in place. When completing this write the metadata updates to point to the new location. When a shorn write (a system crash or power loss in the middle of writing a file) occurs, the entire original contents of the file are still available and ZFS discards the incomplete write. This also means that ZFS does not require a man:fsck[8] after an unexpected shutdown.

|[[zfs-term-dataset]]Dataset
|_Dataset_ is the generic term for a ZFS file system, volume, snapshot or clone.
Each dataset has a unique name in the format _poolname/path@snapshot_. The root
of the pool is a dataset as well. Child datasets have hierarchical names like
directories. For example, _mypool/home_, the home dataset, is a child of
_mypool_ and inherits properties from it. Expand this further by creating
_mypool/home/user_. This grandchild dataset will inherit properties from the
parent and grandparent. Set properties on a child to override the defaults
inherited from the parent and grandparent. Administration of datasets and their
children can be crossref:zfs[zfs-zfs-allow,delegated].

|[[zfs-term-filesystem]]File system
|A ZFS dataset is most often used as a file system. Like most other file systems, a ZFS file system mounts somewhere in the systems directory hierarchy and contains files and directories of its own with permissions, flags, and other metadata.

|[[zfs-term-volume]]Volume
|ZFS can also create volumes, which appear as disk devices. Volumes have a lot of the same features as datasets, including copy-on-write, snapshots, clones, and checksumming. Volumes can be useful for running other file system formats on top of ZFS, such as UFS virtualization, or exporting iSCSI extents.

|[[zfs-term-snapshot]]Snapshot
|The crossref:zfs[zfs-term-cow,copy-on-write] (COW) design of ZFS allows for
nearly instantaneous, consistent snapshots with arbitrary names. After taking a
snapshot of a dataset, or a recursive snapshot of a parent dataset that will
include all child datasets, new data goes to new blocks, but without reclaiming
the old blocks as free space. The snapshot contains the original file system
version and the live file system contains any changes made since taking the
snapshot using no other space. New data written to the live file system uses new
blocks to store this data. The snapshot will grow as the blocks are no longer
used in the live file system, but in the snapshot alone. Mounting these snapshots
read-only allows recovering previous file versions. A
crossref:zfs[zfs-zfs-snapshot-rollback,rollback] of a live file system to a specific
snapshot is possible, undoing any changes that took place after taking the
snapshot. Each block in the pool has a reference counter which keeps track of
the snapshots, clones, datasets, or volumes use that block. As files and
snapshots get deleted, the reference count decreases, reclaiming the free space
when no longer referencing a block. Marking snapshots with a
crossref:zfs[zfs-zfs-snapshot-hold,hold] means any attempt to destroy it
returns an `EBUSY` error. Each snapshot can have holds with a unique name each.
The crossref:zfs[zfs-zfs-snapshot-hold,release] command removes the hold so the snapshot can be deleted. Snapshots, cloning, and rolling back works on volumes, but independently mounting does not.

|[[zfs-term-clone]]Clone
|Cloning a snapshot is also possible. A clone is a writable version of a snapshot, allowing the file system to fork as a new dataset. As with a snapshot, a clone initially consumes no new space. As new data written to a clone uses new blocks, the size of the clone grows. When blocks are overwritten in the cloned file system or volume, the reference count on the previous block decreases. Removing the snapshot upon which a clone bases is impossible because the clone depends on it. The snapshot is the parent, and the clone is the child. Clones can be _promoted_, reversing this dependency and making the clone the parent and the previous parent the child. This operation requires no new space. Since the amount of space used by the parent and child reverses, it may affect existing quotas and reservations.

|[[zfs-term-bookmark]]Bookmark
|A bookmark records the point in time at which a snapshot was taken, without keeping any of the snapshot data.
Bookmarks serve as the source of incremental crossref:zfs[zfs-zfs-send,`zfs send`] streams, making it possible to destroy the snapshot on the sending side while retaining the ability to send further increments.
Create a bookmark from an existing snapshot with `zfs bookmark`.
See crossref:zfs[zfs-zfs-bookmark,Bookmarks] for details.

|[[zfs-term-hold]]Hold
|A hold is a named tag placed on a snapshot that prevents its destruction.
Attempts to destroy a held snapshot fail with an `EBUSY` error until releasing every hold with `zfs release`.
Holds protect snapshots that backup and replication tools still depend on.
See crossref:zfs[zfs-zfs-snapshot-hold,Snapshot Holds] for details.

|[[zfs-term-checksum]]Checksum
|Every block is also checksummed. The checksum algorithm used is a per-dataset
property, see crossref:zfs[zfs-zfs-set,`set`]. The checksum of each block is
transparently validated when read, allowing ZFS to detect silent corruption. If
the data read does not match the expected checksum, ZFS will attempt to recover
the data from any available redundancy, like mirrors or RAID-Z. Trigger a
validation of all checksums with crossref:zfs[zfs-term-scrub,`scrub`]. Checksum algorithms include:

* `fletcher2`
* `fletcher4`
* `sha256`
* `sha512`
* `skein`
* `edonr`
* `blake3` (since FreeBSD 14.0)

The `fletcher` algorithms are faster, but the cryptographic hashes (`sha256`, `sha512`, `skein`, `edonr`, and `blake3`) have a much lower chance of collisions at the cost of some performance.
The default value of `on` currently selects `fletcher4`; crossref:zfs[zfs-term-deduplication,deduplication] requires a cryptographic hash such as `sha256`.
Deactivating checksums is possible, but strongly discouraged.

|[[zfs-term-compression]]Compression
|Each dataset has a compression property. Since OpenZFS 2.2, new datasets have compression enabled by default (`compression=on`, which selects LZ4). This causes compression of all new data written to the dataset. Beyond a reduction in space used, read and write throughput often increases because fewer blocks need reading or writing.

* _LZ4_ - Added in ZFS pool version 5000 (feature flags), LZ4 is the algorithm that `compression=on` selects and the recommended general-purpose choice. LZ4 works about 50% faster than LZJB when operating on compressible data, and is over three times faster when operating on uncompressible data. LZ4 also decompresses about 80% faster than LZJB. On modern CPUs, LZ4 can often compress at over 500 MB/s, and decompress at over 1.5 GB/s (per single CPU core).

* _ZSTD_ - Zstandard offers higher compression ratios than LZ4 with a configurable trade-off between speed and compression, ranging from the fast `zstd-fast` variants to `zstd-19` for maximum space savings. See crossref:zfs[zfs-zfs-compression-zstd,Zstandard Compression] for details.

* _LZJB_ - A legacy compression algorithm, created by Jeff Bonwick (one of the original creators of ZFS). LZJB offers good compression with less CPU overhead compared to GZIP. LZ4 has replaced it as the default algorithm; prefer LZ4 or ZSTD for new datasets.

* _GZIP_ - A popular stream compression algorithm available in ZFS. One of the main advantages of using GZIP is its configurable level of compression. When setting the `compress` property, the administrator can choose the level of compression, ranging from `gzip1`, the lowest level of compression, to `gzip9`, the highest level of compression. This gives the administrator control over how much CPU time to trade for saved disk space.

* _ZLE_ - Zero Length Encoding is a special compression algorithm that compresses continuous runs of zeros alone. This compression algorithm is useful when the dataset contains large blocks of zeros.

|[[zfs-term-copies]]Copies
|When set to a value greater than 1, the `copies` property instructs ZFS to
maintain copies of each block in the crossref:zfs[zfs-term-filesystem,file
system] or crossref:zfs[zfs-term-volume,volume]. Setting this property on important datasets provides added redundancy from which to recover a block that does not match its checksum. In pools without redundancy, the copies feature is the single form of redundancy. The copies feature can recover from a single bad sector or other forms of minor corruption, but it does not protect the pool from the loss of an entire disk.

|[[zfs-term-deduplication]]Deduplication
|Checksums make it possible to detect duplicate blocks when writing data. With deduplication, the reference count of an existing, identical block increases, saving storage space. ZFS keeps a deduplication table (DDT) in memory to detect duplicate blocks. The table contains a list of unique checksums, the location of those blocks, and a reference count. When writing new data, ZFS calculates checksums and compares them to the list. When finding a match it uses the existing block. Using the SHA256 checksum algorithm with deduplication provides a secure cryptographic hash. Deduplication is tunable. If `dedup` is `on`, then a matching checksum means that the data is identical. Setting `dedup` to `verify`, ZFS performs a byte-for-byte check on the data ensuring they are actually identical. If the data is not identical, ZFS will note the hash collision and store the two blocks separately. As the DDT must store the hash of each unique block, it consumes a large amount of memory. A general rule of thumb is 5-6 GB of RAM per 1 TB of deduplicated data. In situations not practical to have enough RAM to keep the entire DDT in memory, performance will suffer greatly as the DDT must read from disk before writing each new block. Deduplication can use L2ARC to store the DDT, providing a middle ground between fast system memory and slower disks. Consider using compression instead, which often provides nearly as much space savings without the increased memory.
_Fast dedup_ batches DDT updates in a log, allows pruning stale entries with `zpool ddtprune`, and caps the table size with the `dedup_table_quota` pool property; it requires OpenZFS 2.3 or later, first available in FreeBSD 15.0.
See crossref:zfs[zfs-zfs-deduplication,Deduplication] for details.

|[[zfs-term-block-cloning]]Block Cloning
|Block cloning allows a file copy to reference the existing on-disk blocks of the source file instead of duplicating them, so the copy completes almost instantly and consumes no extra space until either file changes.
On FreeBSD, man:cp[1] uses man:copy_file_range[2], so ordinary file copies become block clones when the feature is enabled (the default on FreeBSD 15.0).
The `bcloneused`, `bclonesaved`, and `bcloneratio` pool properties report the resulting space savings.
See crossref:zfs[zfs-zfs-block-cloning,Block Cloning] for details.

|[[zfs-term-scrub]]Scrub
|Instead of a consistency check like man:fsck[8], ZFS has `scrub`. `scrub` reads
all data blocks stored on the pool and verifies their checksums against the
known good checksums stored in the metadata. A periodic check of all the data
stored on the pool ensures the recovery of any corrupted blocks before needing
them. A scrub is not required after an unclean shutdown, but good practice is at
least once every month. ZFS verifies the checksum of each block during
normal use, but a scrub makes certain to check even infrequently used blocks for
silent corruption. ZFS improves data security in archival storage situations.
Pause a running scrub with `zpool scrub -p` and resume it later by running `zpool scrub` again.
See crossref:zfs[zfs-zpool-scrub,Scrubbing a Pool] for details.

|[[zfs-term-checkpoint]]Checkpoint
|A checkpoint preserves the entire state of a pool at a single point in time, including pool-wide configuration changes that snapshots cannot capture.
Rewinding to a checkpoint with `zpool import --rewind-to-checkpoint` undoes everything that happened after taking it, such as enabling pool features, adding or removing vdevs, or destroying datasets.
A pool has at most one checkpoint at a time.
See crossref:zfs[zfs-zpool-checkpoint,Pool Checkpoints] for details.

|[[zfs-term-trim]]TRIM
|TRIM notifies SSDs and other flash-based storage which blocks the pool no longer uses, allowing the device to erase them in advance and sustain write performance.
Run `zpool trim` manually, or set the `autotrim` pool property to `on` to trim freed space continuously.
See crossref:zfs[zfs-zpool-trim,TRIM and Initialization] for details.

|[[zfs-term-quota]]Dataset Quota
a|ZFS provides fast and accurate dataset, user, and group space accounting as well as quotas and space reservations. This gives the administrator fine grained control over space allocation and allows reserving space for critical file systems.

ZFS supports different types of quotas: the dataset quota, the
crossref:zfs[zfs-term-refquota,reference quota (refquota)], the
crossref:zfs[zfs-term-userquota,user quota], and the
crossref:zfs[zfs-term-groupquota,group quota].

Quotas limit the total size of a dataset and its descendants, including snapshots of the dataset, child datasets, and the snapshots of those datasets.

[NOTE]
====
Volumes do not support quotas, as the `volsize` property acts as an implicit quota.
====

|[[zfs-term-refquota]]Reference Quota
|A reference quota limits the amount of space a dataset can consume by enforcing a hard limit. This hard limit includes space referenced by the dataset alone and does not include space used by descendants, such as file systems or snapshots.

|[[zfs-term-userquota]]User Quota
|User quotas are useful to limit the amount of space used by the specified user.

|[[zfs-term-groupquota]]Group Quota
|The group quota limits the amount of space that a specified group can consume.

|[[zfs-term-reservation]]Dataset Reservation
|The `reservation` property makes it possible to guarantee an amount of space
for a specific dataset and its descendants. This means that setting a 10 GB
reservation on [.filename]#storage/home/bob# prevents other datasets from using
up all free space, reserving at least 10 GB of space for this dataset. Unlike a
regular crossref:zfs[zfs-term-refreservation,`refreservation`], space used by snapshots and descendant datasets does count against the reservation.

Reservations of any sort are useful in situations such as planning and testing the suitability of disk space allocation in a new system, or ensuring that enough space is available on file systems for audio logs or system recovery procedures and files.

|[[zfs-term-refreservation]]Reference Reservation
|The `refreservation` property makes it possible to guarantee an amount of space
for the use of a specific dataset _excluding_ its descendants. This means that
setting a 10 GB reservation on [.filename]#storage/home/bob#, and another
dataset tries to use the free space, reserving at least 10 GB of space for this
dataset. In contrast to a regular crossref:zfs[zfs-term-reservation,reservation], space used by snapshots and descendant datasets is not counted against the reservation. For example, if taking a snapshot of [.filename]#storage/home/bob#, enough disk space other than the `refreservation` amount must exist for the operation to succeed. Descendants of the main data set are not counted in the `refreservation` amount and so do not encroach on the space set.

|[[zfs-term-boot-environment]]Boot Environment
|A boot environment is a bootable clone of the datasets that hold the FreeBSD system, managed with man:bectl[8].
Creating a boot environment before a system upgrade makes it possible to boot the previous, known-good system from the loader menu if the upgrade causes problems.
See crossref:zfs[zfs-boot-environments,Boot Environments] for details.

|[[zfs-term-resilver]]Resilver
|When replacing a failed disk, ZFS must fill the new disk with the lost data.
_Resilvering_ is the process of writing that data to the replacement device: mirrors resilver by copying the data from the surviving members, while RAID-Z reconstructs it from the parity information distributed across the remaining drives.
Unlike a traditional RAID rebuild, resilvering copies allocated data alone rather than every sector of the device.
A _sequential resilver_ (`zpool attach -s` or `zpool replace -s`) rebuilds mirror and dRAID vdevs even faster by copying blocks in disk order, skipping checksum verification and deferring it to an automatically scheduled scrub.
See crossref:zfs[zfs-zpool-resilver,Dealing with Failed Devices] for details.

|[[zfs-term-online]]Online
|A pool or vdev in the `Online` state has its member devices connected and fully operational. Individual devices in the `Online` state are functioning.

|[[zfs-term-offline]]Offline
|The administrator puts individual devices in an `Offline` state if enough
redundancy exists to avoid putting the pool or vdev into a
crossref:zfs[zfs-term-faulted,Faulted] state. An administrator may choose to offline a disk in preparation for replacing it, or to make it easier to identify.

|[[zfs-term-degraded]]Degraded
|A pool or vdev in the `Degraded` state has one or more disks that disappeared
or failed. The pool is still usable, but if other devices fail, the pool may
become unrecoverable. Reconnecting the missing devices or replacing the failed
disks will return the pool to an crossref:zfs[zfs-term-online,Online] state
after the reconnected or new device has completed the
crossref:zfs[zfs-term-resilver,Resilver] process.

|[[zfs-term-faulted]]Faulted
|A pool or vdev in the `Faulted` state is no longer operational. Accessing the
data is no longer possible. A pool or vdev enters the `Faulted` state when the
number of missing or failed devices exceeds the level of redundancy in the vdev.
If reconnecting missing devices the pool will return to an
crossref:zfs[zfs-term-online,Online] state. Insufficient redundancy to compensate for the number of failed disks loses the pool contents and requires restoring from backups.

|[[zfs-term-unavail]]Unavail
|A device in the `Unavail` state cannot be opened, because it is missing or inaccessible.
The pool continues operating if enough redundancy exists to compensate, running in a crossref:zfs[zfs-term-degraded,Degraded] state.
If a top-level vdev is `Unavail`, accessing the pool contents is impossible.

|[[zfs-term-removed]]Removed
|A device in the `Removed` state was physically detached while the system was running.
Device removal detection is hardware-dependent and unsupported on some platforms.
When the device reconnects, man:zfsd[8] brings it back online; if the device does not return, zfsd activates an available hot spare in its place.
|===
