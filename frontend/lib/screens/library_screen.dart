import 'package:flutter/material.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(0.6),
        elevation: 0,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 24.0, top: 8, bottom: 8),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF262626), // surface-container-highest
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              'https://lh3.googleusercontent.com/aida-public/AB6AXuBsrxK-5EH4fS-tf-35w7jgjvzvhy45sY6BLDmM1iE5k3r4LBR8cKoo4fg08Bb8ktZXPmX-befmyVvtRT_QpPwgq_BDQ5sxDC_G-cvZxdd9kKCIqNiwW1DTAKU_2e-BhLX9oJmL5DUjO0vV6FSK3plL7vmQQWF17QBAsi7kTFTP8edKNfx9m5jzIuY60Ru3M3mAaE-O4AkPh883FsXtaPkH7vRaaL5Lr8QJOQUPWATPcl7dUCe0EY_a2-idOPnGVc1V0P9jcHDirMNC',
              fit: BoxFit.cover,
            ),
          ),
        ),
        title: Text(
          'Library',
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 28,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          IconButton(
            padding: const EdgeInsets.only(right: 24.0),
            icon: Icon(Icons.search, color: Theme.of(context).colorScheme.primary, size: 28),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildPlaylistsSection(context),
            const SizedBox(height: 32),
            _buildYourArtistsSection(context),
            const SizedBox(height: 32),
            _buildRecentDownloadsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaylistsSection(BuildContext context) {
    // Data list matching the Figma HTML
    final playlists = [
      {
        'title': 'After Hours Mix',
        'subtitle': '48 Tracks • Curated for You',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuD_fDjkwts7DsWfbOS5R5PjM1XmMyl-0E7Z0_eGqDOlPXp8jlvWpFg_CsIZyg7uPDrZLPzl2DvgQeHBgZWVsMZTuJLzdkiwdP39tn4AtaAcBGU4HH6geAvlFrji7QkZUrn1gG33nXni6_iorsttKa_X8-7OFbDMaeNC-OKm7k7Mfc5rd3BbNXkoap_njb5IpL7dfbDr722bEmnV5zvxtKWcgoDBmttfkLbBHnfwsVIpUtvqnJrxkYjb8g6EpruIrK40-qToL3k6KIy2'
      },
      {
        'title': 'Late Night Jazz',
        'subtitle': '120 Tracks • Essential Cuts',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBWxnj7CSvAvK_BJo8AZX_yiSaco_rgTSuykPY-oSHB_mTZQ5QEsz_SKF33UukrGTSCDbmwdL2_yhhfUbddsLVrnzdMGysJ8ieX0zQe8jAj3cmn2xikaUIIuxpb54Z8Q3vNgsoBfd4HKRHR2vtansEe_cD1wreTN7F_hiLpWYjHJESFFVQjG9cxEuMbVfBJc-vTrYzKxQpnTka1gylwJnvzGpkt8-6JpJUDXmtCRyb9rYpmb4ZFwUAI5o3Iri8mFjl9Se0JPG-Xai4f'
      },
      {
        'title': 'Rainy Day Beats',
        'subtitle': '32 Tracks • Chill Focus',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDuKPSnObqQncTVFPi9AzehBKnGbNem5IU1yvxVZb7CZmSR60fWzAHDBrPwFcvWaEB21qpKzrbyiXXXA2lctoEqCfBcSyjbN0CoZgjjtmKwVL27UcYiQLyUhKm4EhfrlDvK5BKFFjV_HJ31cQQhf1UUv2EhnuIxHR8_G3eyteBME3CSFpotWkCYOursL3PLKJmw4TjIooX0Trb_QK6DII2-b4WRhXdqpqVdh-XMe225KGhC9wEgnbs8qiIIcgUtuIUv0kLrvpxdXQN_'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Playlists',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              Text(
                'VIEW ALL',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 280,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            scrollDirection: Axis.horizontal,
            itemCount: playlists.length,
            separatorBuilder: (context, index) => const SizedBox(width: 24),
            itemBuilder: (context, index) {
              final playlist = playlists[index];
              return _buildPlaylistCard(
                title: playlist['title']!,
                subtitle: playlist['subtitle']!,
                imageUrl: playlist['image']!,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPlaylistCard({required String title, required String subtitle, required String imageUrl}) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFF262626),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            imageUrl,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black,
                  Colors.black54,
                  Colors.transparent,
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white10)),
                color: Colors.white10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFFADAAAA), // on-surface-variant
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYourArtistsSection(BuildContext context) {
    final artists = [
      {
        'name': 'Travis Scott',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBmwXcz_UF3KHr5mhHMNPuezzZsAYptAtPLiFz-GQ_CviC2xsVb8ksABrlqV1I8AwyZvoYfzZuV9vabtiEGC1vQZARh-L2paD2frwaX7KmulUmh6xtXDi6hm1N4yrPzRFEtd5-NqpSHC30uUatPOj3zzE4YDuqIzxMYrv4RU-OS6bkxK83ysvYadP9_dMC4hRd1MnS6HIPYzGO3Bwy4bJpJAfDPp_omWllicJ8BMSXM3TWsJmwb3a4aAqsIeXvO0DO1xZox1jFSOsJY'
      },
      {
        'name': '21 Savage',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCYojEp60ZJfXWDyCZVsjj9bQ071q4QPvAnU39LbzlqnxKjokxq-bieghgq4mkbL2d2-nYgQZqsd6D161v0FHk46O-nQQdBT78GuY7DHJyZxZ3pfNNYvMMCF9fYM8Kv6PGqxzU-oJ1xmpAedT0_v6s2PGhcYHyFPe38U0pyO1hbPfRMw7k1PiYzXwaXqjLdLm5IZzzcFrYchQiE8whxppoXsjqrStu_4kIAXQlRKPQLTPtgYC8ZSYYHNmhy1pJl4lOtPpPKGtNZ8JOx'
      },
      {
        'name': 'Metro Boomin',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBO1Q4qqQ6siBm2mY97MtX8nooIUsl6OgHjE5tKlArMLOeNve07wqEby4RMknI_pPmbN9KVBjNPhdh_c9UTcFScPQRyp9pHIbaDrJjNEtabDr5rffk9n6wLzaeo9qBgDRAgCfVSa75f6_73KpGGbjoXbCz_FnA4wysHMGNRepTnO8ZYynTPpi7yUC7EvfqgJWPXXQIqdX8otbVpuu5Ol_vCkvW58hJ9R8M7EgYd8Ak1AiuZSrJKXCYAuBo8PV0pHYGtAgGgUCRIiBTS'
      },
      {
        'name': 'Gunna',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuDx9RzVXJfPBb7LQjP0sY8sptmFIdAVMbzary4YkI84DukzP4AmtKIHBfFlq36Tg_JuL9MwmxpbJuhETgjaLCT2UFQU7YYMmhCPCmpFzSGKAlXSd2yvipYkywotL1Jndao9HecXWdELpDxlvccoy5Lh-zPzgTWHh8hl-MBLDhT3K50ikqtPzPzPxzDGhF0sgFlm83SDwrXAZwN3k_a-o5o8HfnIvh7R_50GMaxtqLvnYnZBknQ1cd-SZNy52XjRuwAI4b4fUwKdCdin'
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.0),
          child: Text(
            'Your Artists',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontWeight: FontWeight.w800,
              fontSize: 24,
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 130, // 96 for avatar + spacing + text
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            scrollDirection: Axis.horizontal,
            itemCount: artists.length,
            separatorBuilder: (context, index) => const SizedBox(width: 32),
            itemBuilder: (context, index) {
              final artist = artists[index];
              return _buildArtistAvatar(
                name: artist['name']!,
                imageUrl: artist['image']!,
                context: context
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildArtistAvatar({required String name, required String imageUrl, required BuildContext context}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
              width: 2,
            ),
          ),
          padding: const EdgeInsets.all(4),
          child: CircleAvatar(
            backgroundImage: NetworkImage(imageUrl),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          name,
          style: const TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentDownloadsSection(BuildContext context) {
    final downloads = [
      {
        'title': 'MELTDOWN (feat. Drake)',
        'subtitle': 'Travis Scott • UTOPIA',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuBdMd3YKMGCp6Su2h8KMGek5SvyjWALvxGffaaLKPeyArxWZGkf9MIIkzhG90F7ZcIPku21PtoalpxBf6HGUWqh09Cds-I1ZCHPgxkhHFjWfvsVOsZMu5QLEFixaYVKaOJdOX4lO53K7YCemnDkquuxnUKLiLseR6YfPQw584MB06hh1eNIuzIH8KDbzDzAzpmbe52Y9PDhfNPtVCg4N-9k-FuaE-LVaSqY9Bylq85IDCIkUN1If2RaUP-W4uu8Kn2Zai-0JtpWd3iL'
      },
      {
        'title': 'Spin Bout U',
        'subtitle': 'Drake, 21 Savage • Her Loss',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuB7WS_A21ufnzTSoUBIowi_CjcXSYfXBVTC4cxTPAoTBKaMzcirZjKOPl9f_a6lhJqs5ab7r3dWc9davCsCF6aNEhuCi0wm9wjp97c4Ft_wvlOz1jmEKHfHjcDFYSCN3PQG_rKvaAfJmmnITSQ8rmRvYpux4HfN_aZILrxpMqgcAaZNC7SP7Y5d-BKZ0ataCtvjpFDIif9NHQ1h4omJ-e7qnmHgyTSqSIiVdmu6hpi_fSrNeRlijmXk7Y0eyR_HI7euk4MjBS336ajg'
      },
      {
        'title': 'Trance',
        'subtitle': 'Metro Boomin, Travis Scott, Young Thug',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuCOOMqNLr6PBQxHjS6wZAUjKg-sYNGoddI-VwsgvSe4k-MRBO_SpW9-MiFcQytcIou3Gc2jdev2veXvEXdfDDZml4CpVg8gvkkuTH_vrVLuGnOvA8FzlV3SGuAN6dNO0VlChiC94iqJeeuLHu0evJhls89dsJLvM5L1oGFXQ6miJc37m-ymTV5-Smt0kWwkQz-9B0onNnno-rjCIcTPLCLeGMCWi4DvjXXHZQQ32D1cMxhF-u-n4z8DqZlUoRZW07upEUnJ28SdpHwJ'
      },
      {
        'title': 'Surround Sound',
        'subtitle': 'JID, 21 Savage, Baby Tate',
        'image': 'https://lh3.googleusercontent.com/aida-public/AB6AXuC_BKZl28t4LGxz7aBZwg2Nb8EhZ2N7McJ13Gmtsy1sJIzXZe50qKmy0N5JT88-Mp0CPINW-seELFfr7597xi3vlLJw-TEGyC_hJkgRPmgNOaPJjgay23D5LhMxSffh3YfoQAhEjETh4m3AN66B6ps0Ej6j0a5pf5Ibt0W6F7Bt7fwn95p3pEi67ktvDIpGI4iAUs_dAuocykq7VQx2io84_MYT4Ro1_bYBNZouLeV74GTf673OuOh0HOpCFhYJdc0x_MMyKriGJfA3'
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                'Recent Downloads',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
              Text(
                'SEE ALL',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...downloads.map((download) => _buildDownloadItem(
            title: download['title']!,
            subtitle: download['subtitle']!,
            imageUrl: download['image']!,
            context: context,
          )),
        ],
      ),
    );
  }

  Widget _buildDownloadItem({required String title, required String subtitle, required String imageUrl, required BuildContext context}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF262626), // surface-container-highest
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(imageUrl, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFFADAAAA), // on-surface-variant
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.download_done,
            color: Theme.of(context).colorScheme.primary,
            size: 24,
          ),
          IconButton(
            padding: EdgeInsets.zero,
            alignment: Alignment.centerRight,
            icon: const Icon(Icons.more_vert, color: Color(0xFFADAAAA)),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}
