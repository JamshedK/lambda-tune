from pkg_resources import resource_listdir, resource_filename


def get_tpch_queries():
    query_files = resource_listdir("lambdatune.benchmarks", "resources/workloads/440_queries_out")

    queries = [(d.replace(".sql", ""), open(resource_filename("lambdatune.benchmarks", f"resources/workloads/440_queries_out/{d}")).read()) for d in query_files]
    
    # Sort by template number first, then variation: q1_1, q1_2, ..., q2_1, q2_2, ...
    queries = sorted(queries, key=lambda k: (int(k[0].split('_')[0][1:]), int(k[0].split('_')[1])))

    return queries