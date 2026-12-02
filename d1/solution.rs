use std::{env, fs};

fn offer(s: &mut [u64; 3], w: &mut usize, k: u64) {
    if k > s[*w] {
        s[*w] = k;
        *w = (0..3).min_by_key(|&i| s[i]).unwrap();
    }
}

fn product(s: [u64; 3], mask: u64) -> u64 {
    s.into_iter().map(|k| (k ^ mask) & 1023).product()
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let mut count = [0u64; 1000];
    let mut top = [0; 3];
    let mut bot = [0; 3];
    let (mut t, mut b) = (0, 0);

    for line in fs::read(env::args_os().nth(1).ok_or("Missing input")?)?
        .split(|&c| c == b'\n').filter(|s| !s.is_empty())
    {
        let n: usize = std::str::from_utf8(line)?.parse()?;
        count[n] += 1;
    }

    for (n, &c) in count.iter().enumerate().filter(|&(_, c)| *c > 0) {
        let k = (c << 10) | n as u64;
        offer(&mut top, &mut t, k);
        offer(&mut bot, &mut b, !k);
    }

    if top[t] == 0 { return Err("Insufficient unique numbers".into()); }
    println!("{}\n{}", product(top, 0), product(bot, 1023));
    Ok(())
}
